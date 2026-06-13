# ============================================================================
# МОДУЛЬ: MSK - ВЫХОДНЫЕ ПАРАМЕТРЫ
# ============================================================================

output "bootstrap_brokers" {
  description = "Список bootstrap брокеров (plaintext, если включен)"
  value       = aws_msk_cluster.main.bootstrap_brokers
}

output "bootstrap_brokers_tls" {
  description = "Список bootstrap брокеров с TLS"
  value       = aws_msk_cluster.main.bootstrap_brokers_tls
}

output "bootstrap_brokers_sasl_iam" {
  description = "Список bootstrap брокеров с аутентификацией SASL/IAM (рекомендуется для EKS)"
  value       = aws_msk_cluster.main.bootstrap_brokers_sasl_iam
}

output "cluster_arn" {
  description = "ARN кластера MSK"
  value       = aws_msk_cluster.main.arn
}

output "zookeeper_connect_string" {
  description = "Строка подключения Zookeeper (для административных задач)"
  value       = aws_msk_cluster.main.zookeeper_connect_string
}
