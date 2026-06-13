# ============================================================================
# ОКРУЖЕНИЕ: LOCAL - ПЕРЕМЕННЫЕ
# ОПИСАНИЕ: Переменные окружения, специфичные для локальной разработки
# ВЕРСИЯ: 1.0.0
# ============================================================================

variable "project_name" {
  description = "Имя проекта"
  type        = string
  default     = "nestjs-microservices"
}

variable "aws_account_id" {
  description = "AWS Account ID (фиктивный для LocalStack)"
  type        = string
  default     = "123456789012"
}

variable "environment" {
  description = "Название окружения"
  type        = string
  default     = "local"
}

variable "cluster_name" {
  description = "Имя EKS кластера для локальной среды"
  type        = string
  default     = "nestjs-local-eks"
}

variable "common_tags" {
  description = "Общие теги для всех ресурсов"
  type        = map(string)
  default = {
    Environment = "local"
    ManagedBy   = "Terraform"
  }
}
