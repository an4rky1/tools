# ============================================================================
# ОКРУЖЕНИЕ: PRODUCTION - ПЕРЕМЕННЫЕ
# ОПИСАНИЕ: Переменные окружения, специфичные для production развертывания
# ВЕРСИЯ: 1.0.0
# ============================================================================

variable "project_name" {
  description = "Имя проекта"
  type        = string
  default     = "nestjs-microservices"
}

variable "aws_account_id" {
  description = "Реальный AWS Account ID для production"
  type        = string
  default     = "123456789012" # Заменить на реальный ID при деплое
}

variable "environment" {
  description = "Название окружения"
  type        = string
  default     = "production"
}

variable "cluster_name" {
  description = "Имя EKS кластера для production среды"
  type        = string
  default     = "nestjs-prod-eks"
}

variable "domain_name" {
  description = "Основной домен для приложения и SSL сертификатов"
  type        = string
  default     = "api.example.com"
}

# --- Переопределения размеров ресурсов для Production ---

variable "db_instance_class" {
  description = "Тип инстанса RDS для production"
  type        = string
  default     = "db.r6g.large"
}

variable "db_multi_az" {
  description = "Включить Multi-AZ для RDS"
  type        = bool
  default     = true
}

variable "node_instance_type" {
  description = "Тип инстанса для EKS Node Group в production"
  type        = string
  default     = "m5.xlarge"
}

variable "node_group_desired_size" {
  description = "Желаемое количество узлов в production (минимум 3 для HA)"
  type        = number
  default     = 3
}

variable "node_group_min_size" {
  description = "Минимальное количество узлов"
  type        = number
  default     = 2
}

variable "node_group_max_size" {
  description = "Максимальное количество узлов для автоскейлинга"
  type        = number
  default     = 10
}

variable "cache_node_type" {
  description = "Тип узла для ElastiCache в production"
  type        = string
  default     = "cache.r6g.large"
}

variable "msk_broker_instance_type" {
  description = "Тип инстанса для брокеров MSK"
  type        = string
  default     = "kafka.m5.large"
}

variable "msk_number_of_brokers" {
  description = "Количество брокеров MSK (кратно количеству AZ, мин. 3)"
  type        = number
  default     = 3
}

# --- Multi-region DR ---

variable "dr_enabled" {
  description = "Включить multi-region DNS failover в us-west-2"
  type        = bool
  default     = false
}

variable "dr_alb_dns_name" {
  description = "DNS имя ALB в DR регионе (из dr/main.tf)"
  type        = string
  default     = ""
}

variable "dr_alb_zone_id" {
  description = "Zone ID ALB в DR регионе"
  type        = string
  default     = ""
}
