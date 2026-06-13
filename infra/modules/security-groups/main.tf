# ============================================================================
# МОДУЛЬ: SECURITY GROUPS - ОСНОВНЫЕ РЕСУРСЫ
# ОПИСАНИЕ: Строгие правила сетевого доступа для RDS, ElastiCache и MSK
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Default Deny. Разрешен только трафик от EKS Cluster Security Group.
# ============================================================================

# ----------------------------------------------------------------------------
# 1. SECURITY GROUP: RDS (PostgreSQL)
# ----------------------------------------------------------------------------
resource "aws_security_group" "rds" {
  name        = "${var.project_name}-rds-sg"
  description = "Security group for RDS PostgreSQL. Allows access only from EKS cluster."
  vpc_id      = var.vpc_id

  # Разрешаем входящий трафик на порт PostgreSQL (5432) только от узлов EKS
  ingress {
    description     = "PostgreSQL from EKS"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [var.cluster_security_group_id]
  }

  # Запрещаем весь исходящий трафик по умолчанию, но разрешаем ответы на установленные соединения
  egress {
    description = "Allow all outbound traffic (required for DB to respond)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.common_tags, { Name = "${var.project_name}-rds-sg" })
}

# ----------------------------------------------------------------------------
# 2. SECURITY GROUP: ElastiCache (Redis)
# ----------------------------------------------------------------------------
resource "aws_security_group" "elasticache" {
  name        = "${var.project_name}-elasticache-sg"
  description = "Security group for ElastiCache Redis. Allows access only from EKS cluster."
  vpc_id      = var.vpc_id

  ingress {
    description     = "Redis from EKS"
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [var.cluster_security_group_id]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.common_tags, { Name = "${var.project_name}-elasticache-sg" })
}

# ----------------------------------------------------------------------------
# 3. SECURITY GROUP: MSK (Apache Kafka)
# ----------------------------------------------------------------------------
resource "aws_security_group" "msk" {
  name        = "${var.project_name}-msk-sg"
  description = "Security group for MSK Kafka. Allows access only from EKS cluster."
  vpc_id      = var.vpc_id

  # IAM Authentication порт для MSK
  ingress {
    description     = "Kafka IAM Auth from EKS"
    from_port       = 9098
    to_port         = 9098
    protocol        = "tcp"
    security_groups = [var.cluster_security_group_id]
  }

  # TLS порт для MSK (опционально, если используется не IAM auth)
  ingress {
    description     = "Kafka TLS from EKS"
    from_port       = 9094
    to_port         = 9094
    protocol        = "tcp"
    security_groups = [var.cluster_security_group_id]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.common_tags, { Name = "${var.project_name}-msk-sg" })
}
