# ============================================================================
# МОДУЛЬ: GUARDDUTY - ОСНОВНЫЕ РЕСУРСЫ
# ОПИСАНИЕ: Включение Amazon GuardDuty для мониторинга угроз
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Непрерывный мониторинг на уровне аккаунта
# ============================================================================

variable "project_name" {
  description = "Имя проекта"
  type        = string
  default     = "nestjs-microservices"
}

variable "enable_s3_protection" {
  description = "Включить ли мониторинг угроз для S3 (GuardDuty for S3)"
  type        = bool
  default     = true
}

variable "enable_kubernetes_protection" {
  description = "Включить ли мониторинг угроз для EKS (GuardDuty for Kubernetes)"
  type        = bool
  default     = true
}

# Включение детектора GuardDuty для текущего региона
resource "aws_guardduty_detector" "main" {
  enable = true

  # Включение расширенных функций (Malware Protection, S3, EKS)
  datasources {
    s3_logs {
      enable = var.enable_s3_protection
    }
    kubernetes {
      audit_logs {
        enable = var.enable_kubernetes_protection
      }
    }
  }

  tags = {
    Name      = "${var.project_name}-guardduty-detector"
    ManagedBy = "Terraform"
  }
}

output "detector_id" {
  description = "ID детектора GuardDuty"
  value       = aws_guardduty_detector.main.id
}
