# ============================================================================
# МОДУЛЬ: IAM AUDIT - ОСНОВНЫЕ РЕСУРСЫ
# ОПИСАНИЕ: Включение IAM Access Analyzer и усиление политики паролей
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Выявление ресурсов, открытых для внешнего доступа, и строгие пароли
# ============================================================================

variable "project_name" {
  description = "Имя проекта"
  type        = string
  default     = "nestjs-microservices"
}

# ----------------------------------------------------------------------------
# 1. IAM ACCESS ANALYZER
# ----------------------------------------------------------------------------
resource "aws_iam_access_analyzer" "main" {
  analyzer_name = "${var.project_name}-account-analyzer"
  type          = "ACCOUNT"

  tags = {
    Name      = "${var.project_name}-access-analyzer"
    ManagedBy = "Terraform"
  }
}

# ----------------------------------------------------------------------------
# 2. IAM ACCOUNT PASSWORD POLICY (Усиление требований к паролям IAM пользователей)
# ----------------------------------------------------------------------------
resource "aws_iam_account_password_policy" "strict" {
  minimum_password_length        = 14
  require_lowercase_characters   = true
  require_numbers                = true
  require_uppercase_characters   = true
  require_symbols                = true
  allow_users_to_change_password = true
  max_password_age               = 90   # Требовать смену пароля каждые 90 дней
  password_reuse_prevention      = 24   # Запретить использование последних 24 паролей
  hard_expiry                    = true # Заблокировать пользователя после истечения срока
}

output "access_analyzer_arn" {
  description = "ARN IAM Access Analyzer"
  value       = aws_iam_access_analyzer.main.arn
}
