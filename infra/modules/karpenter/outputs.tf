# ============================================================================
# МОДУЛЬ: Karpenter — ВЫХОДНЫЕ ПАРАМЕТРЫ
# ВЕРСИЯ: 1.0.0
# ============================================================================

output "node_role_arn" {
  description = "ARN IAM роли для узлов, создаваемых Karpenter"
  value       = aws_iam_role.karpenter_node.arn
}

output "node_instance_profile_name" {
  description = "Имя Instance Profile для Karpenter EC2NodeClass"
  value       = aws_iam_instance_profile.karpenter_node.name
}

output "interruption_queue_arn" {
  description = "ARN SQS очереди для обработки прерываний spot"
  value       = aws_sqs_queue.karpenter.arn
}
