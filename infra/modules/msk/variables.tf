# ============================================================================
# МОДУЛЬ: MSK - ПЕРЕМЕННЫЕ
# ОПИСАНИЕ: Входные параметры для создания кластера Amazon Managed Streaming for Kafka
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
  description = "Список ID приватных подсетей (минимум 2, рекомендуется 3)"
  type        = list(string)
}

variable "msk_security_group_id" {
  description = "ID Security Group для MSK"
  type        = string
}

variable "kafka_version" {
  description = "Версия Apache Kafka"
  type        = string
  default     = "3.5.1"
}

variable "broker_instance_type" {
  description = "Тип инстанса для брокеров Kafka"
  type        = string
  default     = "kafka.t3.small"
}

variable "number_of_broker_nodes" {
  description = "Количество брокерских узлов (должно быть кратно количеству AZ)"
  type        = number
  default     = 3
}

variable "common_tags" {
  description = "Общие теги для ресурсов"
  type        = map(string)
  default = {
    Environment = "development"
    ManagedBy   = "Terraform"
  }
}
