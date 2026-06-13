output "certificate_arn" {
  description = "ARN валидированного SSL сертификата"
  value       = aws_acm_certificate_validation.main.certificate_arn
}
