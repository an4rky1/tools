# ============================================================================
# МОДУЛЬ: RDS - ПЕРЕМЕННЫЕ
# ОПИСАНИЕ: Входные параметры для создания кластера PostgreSQL
# ВЕРСИЯ: 1.0.0
# ЗАВИСИМОСТИ: VPC, Security Groups
# ============================================================================

variable "project_name" {
  description = "Имя проекта для нейминга ресурсов и тегирования"
  type        = string
  default     = "nestjs-microservices"
}

variable "vpc_id" {
  description = "ID VPC, в которой будет развернута база данных"
  type        = string
}

variable "private_subnet_ids" {
  description = "Список ID приватных подсетей для размещения RDS (минимум 2 для HA)"
  type        = list(string)
}

variable "database_security_group_id" {
  description = "ID Security Group, разрешающий доступ к базе данных (из модуля security-groups)"
  type        = string
}

variable "db_name" {
  description = "Имя создаваемой базы данных"
  type        = string
  default     = "nestjs_db"
}

variable "db_username" {
  description = "Имя мастера-пользователя для базы данных"
  type        = string
  default     = "nestjs_admin"
}

variable "db_password" {
  description = "Пароль мастера-пользователя. Должен быть передан через Secrets Manager в production"
  type        = string
  sensitive   = true
  default     = "SuperSecretLocalPassword123!" # Заменить на data.aws_secretsmanager_secret_version в prod
}

variable "instance_class" {
  description = "Тип инстанса RDS (db.t3.micro для dev, db.r6g.large для prod)"
  type        = string
  default     = "db.t3.micro"
}

variable "engine_version" {
  description = "Версия движка PostgreSQL"
  type        = string
  default     = "15.4"
}

variable "multi_az" {
  description = "Включить ли Multi-AZ развертывание для высокой доступности"
  type        = bool
  default     = false # В production рекомендуется true
}

variable "storage_allocated" {
  description = "Выделенный объем хранилища в ГБ"
  type        = number
  default     = 20
}

variable "common_tags" {
  description = "Общие теги для ресурсов"
  type        = map(string)
  default = {
    Environment = "development"
    ManagedBy   = "Terraform"
  }
}
