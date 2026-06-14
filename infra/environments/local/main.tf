# ============================================================================
# ОКРУЖЕНИЕ: LOCAL
# ОПИСАНИЕ: Инфраструктура для локальной разработки через MiniStack.
#            EKS заменён на Kind-кластер. MSK/ALB отключены.
# ВЕРСИЯ: 2.0.0
# ============================================================================

# ----------------------------------------------------------------------------
# 1. СЕТЕВАЯ ИНФРАСТРУКТУРА
# ----------------------------------------------------------------------------
module "vpc" {
  source = "../../modules/vpc"

  project_name       = var.project_name
  vpc_cidr           = "10.0.0.0/16"
  availability_zones = ["us-east-1a"]
  cluster_name       = var.cluster_name
  enable_nat_gateway = true
  single_nat_gateway = true
  common_tags        = var.common_tags
}

# ----------------------------------------------------------------------------
# 2. SECURITY GROUPS (inline — без модуля, без EKS)
# ----------------------------------------------------------------------------
resource "aws_security_group" "rds" {
  name        = "${var.project_name}-rds-sg"
  description = "RDS PostgreSQL — доступ только из VPC"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
    description = "PostgreSQL from VPC"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.common_tags, { Name = "${var.project_name}-rds-sg" })
}

resource "aws_security_group" "elasticache" {
  name        = "${var.project_name}-elasticache-sg"
  description = "ElastiCache Redis — доступ только из VPC"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
    description = "Redis from VPC"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.common_tags, { Name = "${var.project_name}-elasticache-sg" })
}

# ----------------------------------------------------------------------------
# 3. СЕРВИСЫ ДАННЫХ (RDS, ElastiCache)
# ----------------------------------------------------------------------------
resource "random_password" "db" {
  length  = 24
  special = false
}

module "rds" {
  source = "../../modules/rds"

  project_name               = var.project_name
  vpc_id                     = module.vpc.vpc_id
  private_subnet_ids         = module.vpc.private_subnet_ids
  database_security_group_id = aws_security_group.rds.id
  db_name                    = "nestjs_db"
  db_username                = "nestjs_admin"
  db_password                = random_password.db.result
  instance_class             = var.db_instance_class
  multi_az                   = var.db_multi_az
  common_tags = var.common_tags
}

# ElastiCache: single-node Redis cluster via aws_elasticache_cluster
# (не модуль, т.к. MiniStack не поддерживает DescribeCacheClusters для репликаций)
resource "aws_elasticache_subnet_group" "redis" {
  name       = "${var.project_name}-redis-subnet-group"
  subnet_ids = module.vpc.private_subnet_ids

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-redis-subnet-group"
  })
}

resource "aws_elasticache_parameter_group" "redis" {
  name   = "${var.project_name}-redis-params"
  family = "redis7"

  parameter {
    name  = "maxmemory-policy"
    value = "allkeys-lru"
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-redis-params"
  })
}

resource "aws_elasticache_cluster" "redis" {
  cluster_id           = "${var.project_name}-redis"
  engine               = "redis"
  engine_version       = "7.0"
  node_type            = var.cache_node_type
  num_cache_nodes      = 1
  subnet_group_name    = aws_elasticache_subnet_group.redis.name
  security_group_ids   = [aws_security_group.elasticache.id]
  parameter_group_name = aws_elasticache_parameter_group.redis.name
  apply_immediately    = true

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-redis"
  })
}

# ----------------------------------------------------------------------------
# 4. ХРАНИЛИЩЕ (S3)
# ----------------------------------------------------------------------------
module "s3_artifacts" {
  source = "../../modules/s3"

  project_name       = var.project_name
  aws_account_id     = var.aws_account_id
  environment        = var.environment
  bucket_suffix      = "artifacts"
  versioning_enabled = false
  common_tags        = var.common_tags
}
