# ============================================================================
# МОДУЛЬ: IAM - ПЕРЕМЕННЫЕ
# ОПИСАНИЕ: Входные параметры для создания IAM ролей и политик IRSA (IAM Roles for Service Accounts)
# ВЕРСИЯ: 1.0.0
# ЗАВИСИМОСТИ: EKS OIDC Provider (Фаза 1.2)
# ============================================================================

variable "project_name" {
  description = "Имя проекта, используется для нейминга ресурсов и тегирования"
  type        = string
  default     = "nestjs-microservices"
}

variable "aws_account_id" {
  description = "AWS Account ID, необходим для формирования ARN ресурсов и trust policies"
  type        = string
  default     = "123456789012" # Реалистичный пример, переопределяется в terraform.tfvars
}

variable "cluster_name" {
  description = "Имя EKS кластера для тегирования и контекста"
  type        = string
  default     = "nestjs-local-eks"
}

variable "oidc_provider_url" {
  description = "URL OIDC провайдера EKS (без https://) для trust policy"
  type        = string
}

variable "oidc_provider_arn" {
  description = "ARN OIDC провайдера EKS для trust policy"
  type        = string
}

variable "common_tags" {
  description = "Общие теги, применяемые ко всем IAM ресурсам"
  type        = map(string)
  default = {
    Environment = "development"
    ManagedBy   = "Terraform"
  }
}
