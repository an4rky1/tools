# ============================================================================
# МОДУЛЬ: IAM - ВЫХОДНЫЕ ПАРАМЕТРЫ
# ОПИСАНИЕ: Экспорт ARN созданных ролей для использования в Helm values (annotations)
# ВЕРСИЯ: 1.0.0
# ============================================================================

output "alb_controller_role_arn" {
  description = "ARN IAM роли для AWS Load Balancer Controller"
  value       = aws_iam_role.alb_controller.arn
}

output "external_secrets_role_arn" {
  description = "ARN IAM роли для External Secrets Operator"
  value       = aws_iam_role.external_secrets.arn
}

output "cluster_autoscaler_role_arn" {
  description = "ARN IAM роли для Cluster Autoscaler"
  value       = aws_iam_role.cluster_autoscaler.arn
}

output "karpenter_controller_role_arn" {
  description = "ARN IAM роли для Karpenter Controller"
  value       = aws_iam_role.karpenter_controller.arn
}
