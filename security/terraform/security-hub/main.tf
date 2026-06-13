# ============================================================================
# МОДУЛЬ: SECURITY HUB - ОСНОВНЫЕ РЕСУРСЫ
# ОПИСАНИЕ: Включение AWS Security Hub и подписка на стандарты CIS
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Централизованное управление безопасностью и соответствием требованиям
# ============================================================================

variable "project_name" {
  description = "Имя проекта"
  type        = string
  default     = "nestjs-microservices"
}

# Включение Security Hub в регионе
resource "aws_securityhub_account" "main" {
  # Auto-enable controls для новых регионов (опционально)
  auto_enable_controls = true
}

# Подписка на стандарт CIS AWS Foundations Benchmark v1.4.0
resource "aws_securityhub_standards_subscription" "cis" {
  depends_on = [aws_securityhub_account.main]

  standards_arn = "arn:aws:securityhub:${data.aws_region.current.name}::standards/cis-aws-foundations-benchmark/v/1.4.0"
}

# Подписка на стандарт AWS Foundational Security Best Practices v1.0.0
resource "aws_securityhub_standards_subscription" "fsbp" {
  depends_on = [aws_securityhub_account.main]

  standards_arn = "arn:aws:securityhub:${data.aws_region.current.name}::standards/aws-foundational-security-best-practices/v/1.0.0"
}

data "aws_region" "current" {}

output "securityhub_enabled" {
  description = "Флаг включения Security Hub"
  value       = true
}
