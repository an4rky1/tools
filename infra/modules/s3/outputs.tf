# ============================================================================
# МОДУЛЬ: S3 - ВЫХОДНЫЕ ПАРАМЕТРЫ
# ============================================================================

output "bucket_name" {
  description = "Имя созданного S3 бакета"
  value       = aws_s3_bucket.main.bucket
}

output "bucket_arn" {
  description = "ARN S3 бакета (используется в IAM политиках)"
  value       = aws_s3_bucket.main.arn
}

output "bucket_domain_name" {
  description = "Доменное имя бакета (например, bucket-name.s3.amazonaws.com)"
  value       = aws_s3_bucket.main.bucket_domain_name
}
