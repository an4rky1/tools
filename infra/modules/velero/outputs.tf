# ============================================================================
# МОДУЛЬ: Velero — ВЫХОДНЫЕ ПАРАМЕТРЫ
# ВЕРСИЯ: 1.0.0
# ============================================================================

output "bucket_name" {
  description = "Имя S3 bucket для бэкапов Velero"
  value       = aws_s3_bucket.velero.id
}

output "bucket_arn" {
  description = "ARN S3 bucket"
  value       = aws_s3_bucket.velero.arn
}

output "velero_role_arn" {
  description = "ARN IAM роли Velero для ServiceAccount annotation"
  value       = aws_iam_role.velero.arn
}
