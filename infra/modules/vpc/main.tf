# ============================================================================
# МОДУЛЬ: VPC - ОСНОВНЫЕ РЕСУРСЫ
# ОПИСАНИЕ: Создает VPC, Internet Gateway, NAT Gateway, подсети и таблицы маршрутизации
# ВЕРСИЯ: 1.0.0
# ЗАВИСИМОСТИ: Нет (корневой модуль)
# ============================================================================

# ----------------------------------------------------------------------------
# 1. ОСНОВНАЯ VPC
# ----------------------------------------------------------------------------
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true # Обязательно для EKS service discovery и внутренних доменов
  enable_dns_support   = true # Обязательно для работы Route53 private hosted zones

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-vpc"
      # Специальный тег, требуемый AWS Load Balancer Controller для EKS
      "kubernetes.io/cluster/${var.cluster_name}" = "shared"
    }
  )
}

# ----------------------------------------------------------------------------
# 2. INTERNET GATEWAY (Для публичных подсетей)
# ----------------------------------------------------------------------------
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-igw"
    }
  )
}

# ----------------------------------------------------------------------------
# 3. ПОДСЕТИ (SUBNETS)
# ----------------------------------------------------------------------------

# Публичные подсети (для ALB, NAT Gateway, Bastion)
resource "aws_subnet" "public" {
  count = length(var.availability_zones)

  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index)
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true # Автоматическое назначение публичного IP

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-public-subnet-${count.index + 1}"
      # Тег для AWS Load Balancer Controller (разрешает создание публичных ALB)
      "kubernetes.io/role/elb" = "1"
    }
  )
}

# Приватные подсети (для EKS Nodes, RDS, ElastiCache, MSK)
resource "aws_subnet" "private" {
  count = length(var.availability_zones)

  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index + length(var.availability_zones))
  availability_zone = var.availability_zones[count.index]

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-private-subnet-${count.index + 1}"
      # Тег для AWS Load Balancer Controller (разрешает создание внутренних NLB/ALB)
      "kubernetes.io/role/internal-elb" = "1"
    }
  )
}

# ----------------------------------------------------------------------------
# 4. NAT GATEWAY (Для исходящего трафика из приватных подсетей)
# ----------------------------------------------------------------------------

# Elastic IP для NAT Gateway
resource "aws_eip" "nat" {
  count  = var.enable_nat_gateway && var.single_nat_gateway ? 1 : 0
  domain = "vpc"

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-nat-eip"
    }
  )
}

# Сам NAT Gateway (размещаем в первой публичной подсети для простоты)
resource "aws_nat_gateway" "main" {
  count = var.enable_nat_gateway && var.single_nat_gateway ? 1 : 0

  allocation_id = aws_eip.nat[0].id
  subnet_id     = aws_subnet.public[0].id

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-nat-gw"
    }
  )

  depends_on = [aws_internet_gateway.main]
}

# ----------------------------------------------------------------------------
# 5. ТАБЛИЦЫ МАРШРУТИЗАЦИИ (ROUTE TABLES)
# ----------------------------------------------------------------------------

# Публичная таблица маршрутизации
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-public-rt"
    }
  )
}

# Приватная таблица маршрутизации
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  # Маршрут в интернет через NAT Gateway (если включен)
  dynamic "route" {
    for_each = var.enable_nat_gateway && var.single_nat_gateway ? [1] : []
    content {
      cidr_block     = "0.0.0.0/0"
      nat_gateway_id = aws_nat_gateway.main[0].id
    }
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-private-rt"
    }
  )
}

# ----------------------------------------------------------------------------
# 6. АССОЦИАЦИЯ ПОДСЕТЕЙ С ТАБЛИЦАМИ МАРШРУТИЗАЦИИ
# ----------------------------------------------------------------------------

resource "aws_route_table_association" "public" {
  count = length(var.availability_zones)

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
  count = length(var.availability_zones)

  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

# ----------------------------------------------------------------------------
# 7. VPC ENDPOINTS (Опционально, но рекомендовано для безопасности и экономии)
# ----------------------------------------------------------------------------

# S3 Gateway Endpoint (бесплатный, ускоряет доступ к S3/ECR из приватных подсетей)
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${data.aws_region.current.name}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private.id]

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-s3-endpoint"
    }
  )
}

# Получаем текущий регион для формирования имени сервиса endpoint
data "aws_region" "current" {}
