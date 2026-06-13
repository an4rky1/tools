# ============================================================================
# МОДУЛЬ: WAF - ПЕРЕМЕННЫЕ
# ОПИСАНИЕ: Входные параметры для создания AWS WAFv2 WebACL
# ВЕРСИЯ: 1.0.0
# ЗАВИСИМОСТИ: Нет (корневой модуль безопасности)
# ============================================================================

variable "project_name" {
  description = "Имя проекта, используется для нейминга ресурсов и тегирования"
  type        = string
  default     = "nestjs-microservices"
}

variable "scope" {
  description = "Область применения WAF: REGIONAL (для ALB/API Gateway) или CLOUDFRONT"
  type        = string
  default     = "REGIONAL"

  validation {
    condition     = contains(["REGIONAL", "CLOUDFRONT"], var.scope)
    error_message = "Scope must be either REGIONAL or CLOUDFRONT."
  }
}

variable "resource_arn" {
  description = "ARN ресурса (ALB или API Gateway), к которому будет привязан WAF"
  type        = string
  default     = "" # Опционально, можно сделать ассоциацию позже через aws_wafv2_web_acl_association
}

variable "rate_limit" {
  description = "Лимит запросов с одного IP-адреса за 5 минут (Rate-based rule)"
  type        = number
  default     = 2000
}

variable "common_tags" {
  description = "Общие теги, применяемые ко всем ресурсам модуля"
  type        = map(string)
  default = {
    Environment = "production"
    ManagedBy   = "Terraform"
    Compliance  = "SOC2"
  }
}
