# ============================================================================
# ОКРУЖЕНИЕ: DR — ВЫХОДНЫЕ ПАРАМЕТРЫ
# ОПИСАНИЕ: Используются в production/main.tf для Route53 failover
# ВЕРСИЯ: 1.0.0
# ============================================================================

output "dr_alb_dns_name" {
  description = "DNS имя ALB в DR регионе (для Route53 failover)"
  value       = module.alb.alb_dns_name
}

output "dr_alb_zone_id" {
  description = "Zone ID ALB в DR регионе"
  value       = module.alb.alb_zone_id
}

output "cluster_endpoint" {
  description = "Endpoint DR EKS кластера"
  value       = module.eks.cluster_endpoint
}
