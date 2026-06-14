# ============================================================================
# МОДУЛЬ: ELASTICACHE - ПЕРЕМЕННЫЕ
# ОПИСАНИЕ: Входные параметры для создания кластера Redis
# ВЕРСИЯ: 1.0.0
# ============================================================================

variable "project_name" {
  description = "Имя проекта для нейминга ресурсов"
  type        = string
  default     = "nestjs-microservices"
}

variable "vpc_id" {
  description = "ID VPC"
  type        = string
}

variable "private_subnet_ids" {
  description = "Список ID приватных подсетей"
  type        = list(string)
}

variable "cache_security_group_id" {
  description = "ID Security Group для ElastiCache"
  type        = string
}

variable "node_type" {
  description = "Тип узла (cache.t3.micro для dev, cache.r6g.large для prod)"
  type        = string
  default     = "cache.t3.micro"
}

variable "engine_version" {
  description = "Версия движка Redis"
  type        = string
  default     = "7.0"
}

variable "cluster_mode_enabled" {
  description = "Включить ли режим кластера Redis (требуется для шардирования)"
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
