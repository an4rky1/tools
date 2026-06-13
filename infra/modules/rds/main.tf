# ============================================================================
# МОДУЛЬ: RDS - ОСНОВНЫЕ РЕСУРСЫ
# ОПИСАНИЕ: PostgreSQL с шифрованием, параметрами и группой подсетей
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Безопасность по умолчанию (шифрование, приватные подсети)
# ============================================================================

# ----------------------------------------------------------------------------
# 1. SUBNET GROUP
# ----------------------------------------------------------------------------
resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-db-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-db-subnet-group"
  })
}

# ----------------------------------------------------------------------------
# 2. PARAMETER GROUP
# ----------------------------------------------------------------------------
resource "aws_db_parameter_group" "main" {
  name   = "${var.project_name}-pg-params"
  family = "postgres15"

  # Оптимизация для NestJS / TypeORM: увеличение лимита подключений и таймаутов
  parameter {
    name  = "max_connections"
    value = "200"
  }

  parameter {
    name  = "idle_in_transaction_session_timeout"
    value = "30000" # 30 секунд, предотвращает блокировки от зависших транзакций
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-pg-params"
  })
}

# ----------------------------------------------------------------------------
# 3. RDS INSTANCE
# ----------------------------------------------------------------------------
resource "aws_db_instance" "main" {
  identifier = "${var.project_name}-postgres"

  engine         = "postgres"
  engine_version = var.engine_version
  instance_class = var.instance_class

  allocated_storage     = var.storage_allocated
  max_allocated_storage = 100 # Автоматическое масштабирование хранилища до 100 ГБ

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [var.database_security_group_id]
  parameter_group_name   = aws_db_parameter_group.main.name

  # Безопасность и надежность
  storage_encrypted        = true
  multi_az                 = var.multi_az
  delete_automated_backups = false
  backup_retention_period  = var.multi_az ? 7 : 1 # 7 дней для prod, 1 для dev
  skip_final_snapshot      = true                 # В production рекомендуется false с указанием final_snapshot_identifier

  # Мониторинг
  performance_insights_enabled          = true
  performance_insights_retention_period = 7

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-postgres"
  })

  # Зависимость от создания подсетей и групп безопасности
  depends_on = [
    aws_db_subnet_group.main,
    aws_db_parameter_group.main
  ]
}
