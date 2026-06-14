# ============================================================================
# МОДУЛЬ: Velero — ПЕРЕМЕННЫЕ
# ВЕРСИЯ: 1.0.0
# ============================================================================

variable "project_name" {
  description = "Имя проекта"
  type        = string
}

variable "aws_account_id" {
  description = "AWS Account ID"
  type        = string
}

variable "oidc_provider_url" {
  description = "URL OIDC провайдера EKS"
  type        = string
}

variable "oidc_provider_arn" {
  description = "ARN OIDC провайдера EKS"
  type        = string
}

variable "backup_retention_days" {
  description = "Дней хранить бэкапы в S3"
  type        = number
  default     = 30
}

variable "common_tags" {
  description = "Общие теги"
  type        = map(string)
  default     = {}
}

# --- Cross-region replication ---

variable "replication_enabled" {
  description = "Включить cross-region replication в DR"
  type        = bool
  default     = false
}

variable "replication_destination_bucket_arn" {
  description = "ARN destination bucket в DR регионе"
  type        = string
  default     = ""
}

variable "replication_destination_region" {
  description = "Регион destination bucket"
  type        = string
  default     = ""
}
