# ============================================================================
# МОДУЛЬ: EKS - ПЕРЕМЕННЫЕ
# ОПИСАНИЕ: Входные параметры для создания EKS кластера, Node Group и OIDC
# ВЕРСИЯ: 1.0.0
# ЗАВИСИМОСТИ: Модуль VPC (vpc_id, subnet_ids)
# ============================================================================

# ----------------------------------------------------------------------------
# ОСНОВНЫЕ ПАРАМЕТРЫ КЛАСТЕРА
# ----------------------------------------------------------------------------

variable "project_name" {
  description = "Имя проекта, используется для тегирования и нейминга ресурсов"
  type        = string
  default     = "nestjs-microservices"
}

variable "cluster_name" {
  description = "Уникальное имя EKS кластера"
  type        = string
  default     = "nestjs-local-eks"
}

variable "cluster_version" {
  description = "Версия Kubernetes для EKS кластера"
  type        = string
  default     = "1.30"
}

# ----------------------------------------------------------------------------
# СЕТЕВЫЕ ПАРАМЕТРЫ (из модуля VPC)
# ----------------------------------------------------------------------------

variable "vpc_id" {
  description = "ID VPC, в которой будет развернут EKS кластер"
  type        = string
}

variable "private_subnet_ids" {
  description = "Список ID приватных подсетей для размещения EKS Node Group"
  type        = list(string)
}

variable "public_subnet_ids" {
  description = "Список ID публичных подсетей (для Load Balancers, опционально для Node Group)"
  type        = list(string)
  default     = []
}

# ----------------------------------------------------------------------------
# ПАРАМЕТРЫ NODE GROUP (УПРАВЛЯЕМЫЕ УЗЛЫ)
# ----------------------------------------------------------------------------

variable "node_group_name" {
  description = "Имя управляемой группы узлов (Managed Node Group)"
  type        = string
  default     = "nestjs-microservices-mng"
}

variable "node_instance_type" {
  description = "Тип EC2 инстансов для worker nodes (t3.medium для dev, m5.xlarge для prod)"
  type        = string
  default     = "t3.medium"
}

variable "node_group_desired_size" {
  description = "Желаемое количество узлов в группе"
  type        = number
  default     = 2
}

variable "node_group_min_size" {
  description = "Минимальное количество узлов для автоскейлинга"
  type        = number
  default     = 1
}

variable "node_group_max_size" {
  description = "Максимальное количество узлов для автоскейлинга"
  type        = number
  default     = 5
}

# ----------------------------------------------------------------------------
# ДОПОЛНИТЕЛЬНЫЕ НАСТРОЙКИ
# ----------------------------------------------------------------------------

variable "cluster_endpoint_public_access" {
  description = "Разрешить публичный доступ к API-серверу EKS. Для production рекомендуется false + VPN/Direct Connect"
  type        = bool
  default     = true
}

variable "karpenter_node_role_arn" {
  description = "ARN IAM роли для узлов Karpenter (добавляется в aws-auth)"
  type        = string
  default     = ""
}

variable "enable_fargate_profile" {
  description = "Создавать ли Fargate профиль для системных pod-ов (CoreDNS и т.д.)"
  type        = bool
  default     = false
}

variable "common_tags" {
  description = "Общие теги, применяемые ко всем ресурсам модуля"
  type        = map(string)
  default = {
    Environment = "development"
    ManagedBy   = "Terraform"
  }
}
