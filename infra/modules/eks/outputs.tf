# ============================================================================
# МОДУЛЬ: EKS - ВЫХОДНЫЕ ПАРАМЕТРЫ
# ОПИСАНИЕ: Экспорт критически важных данных для kubeconfig, IRSA и других модулей
# ВЕРСИЯ: 1.0.0
# ============================================================================

output "cluster_name" {
  description = "Имя созданного EKS кластера"
  value       = aws_eks_cluster.main.name
}

output "cluster_endpoint" {
  description = "Endpoint для подключения к Kubernetes API"
  value       = aws_eks_cluster.main.endpoint
}

output "cluster_ca_certificate" {
  description = "Сертификат CA кластера (в base64) для аутентификации"
  value       = aws_eks_cluster.main.certificate_authority[0].data
  sensitive   = true
}

output "oidc_provider_arn" {
  description = "ARN OIDC провайдера для настройки IRSA (IAM Roles for Service Accounts)"
  value       = aws_iam_openid_connect_provider.eks.arn
}

output "oidc_provider_url" {
  description = "URL OIDC провайдера (без https://) для использования в trust policies"
  value       = replace(aws_iam_openid_connect_provider.eks.url, "https://", "")
}

output "node_group_arn" {
  description = "ARN управляемой группы узлов (Managed Node Group)"
  value       = aws_eks_node_group.main.arn
}

output "cluster_security_group_id" {
  description = "ID Security Group, созданного EKS для кластера"
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
}
