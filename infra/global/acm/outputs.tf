# ============================================================================
# МОДУЛЬ: ACM (Global) - ВЫХОДНЫЕ ПАРАМЕТРЫ
# ОПИСАНИЕ: Экспорт данных SSL сертификата для ALB и Ingress конфигураций
# ВЕРСИЯ: 1.0.0
# ============================================================================

output "certificate_arn" {
  description = "ARN валидированного SSL сертификата. Используется в ALB listener и Ingress annotations"
  value       = aws_acm_certificate_validation.main.certificate_arn
}

output "certificate_domain_name" {
  description = "Основной домен, для которого выпущен сертификат"
  value       = aws_acm_certificate.main.domain_name
}

output "validation_dns_records" {
  description = "DNS записи для ручной валидации (если автоматическая через Route53 недоступна)"
  value = {
    for dvo in aws_acm_certificate.main.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }
}
