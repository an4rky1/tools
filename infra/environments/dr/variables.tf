# ============================================================================
# ОКРУЖЕНИЕ: DR — ПЕРЕМЕННЫЕ
# ВЕРСИЯ: 1.0.0
# ============================================================================

variable "project_name" {
  description = "Имя проекта"
  type        = string
  default     = "nestjs-microservices"
}

variable "aws_account_id" {
  description = "AWS Account ID"
  type        = string
  default     = "123456789012"
}

variable "environment" {
  description = "Название окружения"
  type        = string
  default     = "dr"
}

variable "cluster_name" {
  description = "Имя EKS кластера в DR регионе"
  type        = string
  default     = "nestjs-dr-eks"
}

variable "domain_name" {
  description = "Основной домен"
  type        = string
  default     = "api.example.com"
}

variable "db_instance_class" {
  description = "Тип инстанса RDS replica"
  type        = string
  default     = "db.r6g.large"
}

variable "common_tags" {
  description = "Общие теги"
  type        = map(string)
  default = {
    Environment = "dr"
    ManagedBy   = "Terraform"
  }
}
