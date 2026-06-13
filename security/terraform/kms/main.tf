# ============================================================================
# МОДУЛЬ: KMS - ОСНОВНЫЕ РЕСУРСЫ
# ОПИСАНИЕ: Создание KMS ключей с автоматическим вращением для EKS, RDS, S3
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Шифрование данных в покое (Encryption at Rest) по умолчанию
# ============================================================================

# ----------------------------------------------------------------------------
# 1. KMS KEY FOR EKS SECRETS
# ----------------------------------------------------------------------------
resource "aws_kms_key" "eks_secrets" {
  description             = "KMS key for encrypting EKS secrets in ${var.project_name}"
  deletion_window_in_days = var.deletion_window_in_days
  enable_key_rotation     = true # Обязательно для compliance

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "Allow EKS to use the key"
        Effect = "Allow"
        Principal = {
          Service = "eks.amazonaws.com"
        }
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]
        Resource = "*"
      }
    ]
  })

  tags = merge(var.common_tags, {
    Name        = "${var.project_name}-eks-secrets-key"
    Environment = var.environment
  })
}

resource "aws_kms_alias" "eks_secrets" {
  name          = "alias/${var.project_name}/eks/secrets"
  target_key_id = aws_kms_key.eks_secrets.key_id
}

# ----------------------------------------------------------------------------
# 2. KMS KEY FOR S3 / GENERAL PURPOSE
# ----------------------------------------------------------------------------
resource "aws_kms_key" "general" {
  description             = "General purpose KMS key for ${var.project_name} (S3, EBS)"
  deletion_window_in_days = var.deletion_window_in_days
  enable_key_rotation     = true

  tags = merge(var.common_tags, {
    Name        = "${var.project_name}-general-key"
    Environment = var.environment
  })
}

resource "aws_kms_alias" "general" {
  name          = "alias/${var.project_name}/general"
  target_key_id = aws_kms_key.general.key_id
}

data "aws_caller_identity" "current" {}
