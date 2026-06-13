# ============================================================================
# МОДУЛЬ: SECURITY GROUPS - ПЕРЕМЕННЫЕ
# ОПИСАНИЕ: Входные параметры для создания изолированных групп безопасности для сервисов данных
# ВЕРСИЯ: 1.0.0
# ЗАВИСИМОСТИ: VPC (Фаза 1.1), EKS Cluster SG (Фаза 1.2)
# ============================================================================

variable "project_name" {
  description = "Имя проекта для нейминга ресурсов"
  type        = string
  default     = "nestjs-microservices"
}

variable "vpc_id" {
  description = "ID VPC, в которой создаются Security Groups"
  type        = string
}

variable "cluster_security_group_id" {
  description = "ID Security Group EKS кластера. Используется как источник разрешенного трафика"
  type        = string
}

variable "common_tags" {
  description = "Общие теги для ресурсов"
  type        = map(string)
  default = {
    Environment = "development"
    ManagedBy   = "Terraform"
  }
}
