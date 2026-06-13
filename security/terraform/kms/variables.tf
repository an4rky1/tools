# ============================================================================
# МОДУЛЬ: KMS - ПЕРЕМЕННЫЕ
# ОПИСАНИЕ: Входные параметры для создания управляемых ключей шифрования
# ВЕРСИЯ: 1.0.0
# ============================================================================

variable "project_name" {
  description = "Имя проекта для нейминга ключей и алиасов"
  type        = string
  default     = "nestjs-microservices"
}

variable "environment" {
  description = "Окружение (production, staging, local)"
  type        = string
  default     = "production"
}

variable "deletion_window_in_days" {
  description = "Окно ожидания перед удалением ключа (от 7 до 30 дней)"
  type        = number
  default     = 30
}

variable "common_tags" {
  description = "Общие теги для ресурсов KMS"
  type        = map(string)
  default = {
    ManagedBy  = "Terraform"
    Compliance = "SOC2"
  }
}
