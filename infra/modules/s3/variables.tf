# ============================================================================
# МОДУЛЬ: S3 - ПЕРЕМЕННЫЕ
# ОПИСАНИЕ: Входные параметры для создания защищенных S3 бакетов
# ВЕРСИЯ: 1.0.0
# ============================================================================

variable "project_name" {
  description = "Имя проекта для нейминга ресурсов"
  type        = string
  default     = "nestjs-microservices"
}

variable "aws_account_id" {
  description = "AWS Account ID для обеспечения глобальной уникальности имени бакета"
  type        = string
  default     = "123456789012"
}

variable "environment" {
  description = "Окружение (local, staging, production)"
  type        = string
  default     = "development"
}

variable "bucket_suffix" {
  description = "Суффикс для определения назначения бакета (например, 'artifacts', 'logs')"
  type        = string
  default     = "artifacts"
}

variable "versioning_enabled" {
  description = "Включить ли версионирование объектов (рекомендуется для production)"
  type        = bool
  default     = true
}

variable "common_tags" {
  description = "Общие теги для ресурсов"
  type        = map(string)
  default = {
    Environment = "development"
    ManagedBy   = "Terraform"
  }
}
