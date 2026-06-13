# ============================================================================
# МОДУЛЬ: ALB - ПЕРЕМЕННЫЕ
# ОПИСАНИЕ: Входные параметры для создания Application Load Balancer для EKS
# ВЕРСИЯ: 1.0.0
# ЗАВИСИМОСТИ: VPC (public subnets), EKS (cluster security group)
# ============================================================================

variable "project_name" {
  description = "Имя проекта для нейминга ресурсов и тегирования"
  type        = string
  default     = "nestjs-microservices"
}

variable "vpc_id" {
  description = "ID VPC, в которой будет создан ALB"
  type        = string
}

variable "public_subnet_ids" {
  description = "Список ID публичных подсетей для размещения ALB (минимум 2 для HA)"
  type        = list(string)
}

variable "cluster_security_group_id" {
  description = "ID Security Group EKS кластера. ALB будет разрешен доступ к этому SG"
  type        = string
}

variable "domain_name" {
  description = "Основной домен для ALB (используется для создания DNS имени или ACM)"
  type        = string
  default     = "api.local.example.com"
}

variable "internal" {
  description = "Если true, создает внутренний ALB. Если false, создает интернет-ориентированный"
  type        = bool
  default     = false
}

variable "common_tags" {
  description = "Общие теги для ресурсов"
  type        = map(string)
  default = {
    Environment = "development"
    ManagedBy   = "Terraform"
  }
}
