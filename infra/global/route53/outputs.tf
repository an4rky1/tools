# ============================================================================
# МОДУЛЬ: ROUTE53 (Global) - ВЫХОДНЫЕ ПАРАМЕТРЫ
# ОПИСАНИЕ: Экспорт Hosted Zone данных для использования в ACM, Ingress и External DNS
# ВЕРСИЯ: 1.0.0
# ============================================================================

output "hosted_zone_id" {
  description = "ID Hosted Zone, необходимый для Alias записей и ACM валидации"
  value       = data.aws_route53_zone.main.zone_id
}

output "hosted_zone_name" {
  description = "Полное доменное имя зоны (например, example.com.)"
  value       = data.aws_route53_zone.main.name
}

output "hosted_zone_name_servers" {
  description = "Список NS серверов для делегирования домена у регистратора"
  value       = data.aws_route53_zone.main.name_servers
}

output "hosted_zone_arn" {
  description = "ARN зоны для IAM политик и ссылок в других модулях"
  value       = data.aws_route53_zone.main.arn
}
