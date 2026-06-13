# ============================================================================
# МОДУЛЬ: WAF - ВЫХОДНЫЕ ПАРАМЕТРЫ
# ============================================================================

output "web_acl_arn" {
  description = "ARN созданного WAF WebACL"
  value       = aws_wafv2_web_acl.main.arn
}

output "web_acl_id" {
  description = "ID созданного WAF WebACL"
  value       = aws_wafv2_web_acl.main.id
}

output "web_acl_name" {
  description = "Имя созданного WAF WebACL"
  value       = aws_wafv2_web_acl.main.name
}
