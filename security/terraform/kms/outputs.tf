# ============================================================================
# МОДУЛЬ: KMS - ВЫХОДНЫЕ ПАРАМЕТРЫ
# ============================================================================

output "eks_secrets_key_arn" {
  description = "ARN ключа KMS для EKS Secrets"
  value       = aws_kms_key.eks_secrets.arn
}

output "eks_secrets_key_alias" {
  description = "Алиас ключа KMS для EKS Secrets"
  value       = aws_kms_alias.eks_secrets.name
}

output "general_key_arn" {
  description = "ARN общего ключа KMS"
  value       = aws_kms_key.general.arn
}

output "general_key_alias" {
  description = "Алиас общего ключа KMS"
  value       = aws_kms_alias.general.name
}
