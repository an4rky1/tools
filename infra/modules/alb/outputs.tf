# ============================================================================
# МОДУЛЬ: ALB - ВЫХОДНЫЕ ПАРАМЕТРЫ
# ============================================================================

output "alb_arn" {
  description = "ARN созданного Application Load Balancer"
  value       = aws_lb.main.arn
}

output "alb_dns_name" {
  description = "DNS-имя Load Balancer (используется для Route53 записей)"
  value       = aws_lb.main.dns_name
}

output "alb_zone_id" {
  description = "Route53 Zone ID для ALB (необходим для Alias записей)"
  value       = aws_lb.main.zone_id
}

output "target_group_arn" {
  description = "ARN Target Group"
  value       = aws_lb_target_group.main.arn
}

output "alb_security_group_id" {
  description = "ID Security Group, созданного для ALB"
  value       = aws_security_group.alb.id
}
