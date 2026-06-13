# ============================================================================
# МОДУЛЬ: SECURITY GROUPS - ВЫХОДНЫЕ ПАРАМЕТРЫ
# ОПИСАНИЕ: Экспорт ID Security Groups для привязки к ресурсам RDS, ElastiCache, MSK
# ВЕРСИЯ: 1.0.0
# ============================================================================

output "rds_security_group_id" {
  description = "ID Security Group для RDS PostgreSQL"
  value       = aws_security_group.rds.id
}

output "elasticache_security_group_id" {
  description = "ID Security Group для ElastiCache Redis"
  value       = aws_security_group.elasticache.id
}

output "msk_security_group_id" {
  description = "ID Security Group для MSK Kafka"
  value       = aws_security_group.msk.id
}
