# ============================================================================
# МОДУЛЬ: SHIELD - ОСНОВНЫЕ РЕСУРСЫ
# ОПИСАНИЕ: Включение AWS Shield Advanced для защиты от DDoS атак
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Защита критических ресурсов (ALB, Route53, CloudFront)
# ============================================================================

variable "project_name" {
  description = "Имя проекта для нейминга"
  type        = string
  default     = "nestjs-microservices"
}

variable "resource_arn" {
  description = "ARN ресурса для защиты (ALB, CloudFront Distribution или Route53 Hosted Zone)"
  type        = string
}

variable "resource_type" {
  description = "Тип ресурса: APPLICATION_LOAD_BALANCER, CLOUDFRONT_DISTRIBUTION, ROUTE_53_HOSTED_ZONE"
  type        = string
  validation {
    condition     = contains(["APPLICATION_LOAD_BALANCER", "CLOUDFRONT_DISTRIBUTION", "ROUTE_53_HOSTED_ZONE"], var.resource_type)
    error_message = "Invalid resource type."
  }
}

resource "aws_shield_protection" "main" {
  name         = "${var.project_name}-shield-protection"
  resource_arn = var.resource_arn

  # Включение защиты от DDoS для указанного ресурса
  # Примечание: Требуется активная подписка AWS Shield Advanced на уровне аккаунта
}

output "protection_id" {
  description = "ID защиты Shield"
  value       = aws_shield_protection.main.id
}
