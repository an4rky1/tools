# ============================================================================
# МОДУЛЬ: ELASTICACHE - ВЫХОДНЫЕ ПАРАМЕТРЫ
# ============================================================================

output "primary_endpoint_address" {
  description = "Адрес primary узла Redis (для записи и чтения)"
  value       = aws_elasticache_replication_group.main.primary_endpoint_address
}

output "primary_endpoint_port" {
  description = "Порт primary узла Redis"
  value       = aws_elasticache_replication_group.main.primary_endpoint_port
}

output "reader_endpoint_address" {
  description = "Адрес reader endpoint (для распределения нагрузки чтения, если >1 узла)"
  value       = var.cluster_mode_enabled ? null : aws_elasticache_replication_group.main.reader_endpoint_address
}

output "arn" {
  description = "ARN группы репликации"
  value       = aws_elasticache_replication_group.main.arn
}
