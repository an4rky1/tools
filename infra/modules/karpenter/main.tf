# ============================================================================
# МОДУЛЬ: Karpenter Node Resources
# ОПИСАНИЕ: IAM role для узлов + SQS + EventBridge для interruption handling
# ВЕРСИЯ: 1.0.0
# ПРИМЕЧАНИЕ: Controller IAM role находится в модуле IAM (избежание cycle dep)
# ============================================================================

locals {
  node_name = "${var.project_name}-karpenter-node"
}

# ----------------------------------------------------------------------------
# 1. IAM ROLE ДЛЯ KARPENTER NODE (EC2 INSTANCES)
# ----------------------------------------------------------------------------
resource "aws_iam_role" "karpenter_node" {
  name = local.node_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = merge(var.common_tags, { Name = local.node_name })
}

resource "aws_iam_role_policy_attachment" "worker" {
  role       = aws_iam_role.karpenter_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "cni" {
  role       = aws_iam_role.karpenter_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "ecr" {
  role       = aws_iam_role.karpenter_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.karpenter_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "karpenter_node" {
  name = local.node_name
  role = aws_iam_role.karpenter_node.name
}

# ----------------------------------------------------------------------------
# 2. SQS QUEUE ДЛЯ INTERRUPTION HANDLING (SPOT)
# ----------------------------------------------------------------------------
resource "aws_sqs_queue" "karpenter" {
  name                      = "${var.project_name}-karpenter-interruption"
  message_retention_seconds = 300
  sqs_managed_sse_enabled   = true
  tags = merge(var.common_tags, { Name = "${var.project_name}-karpenter-sqs" })
}

resource "aws_sqs_queue_policy" "karpenter" {
  queue_url = aws_sqs_queue.karpenter.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "events.amazonaws.com"
        }
        Action   = "sqs:SendMessage"
        Resource = aws_sqs_queue.karpenter.arn
      },
      {
        Effect = "Allow"
        Principal = {
          Service = "sqs.amazonaws.com"
        }
        Action   = "sqs:SendMessage"
        Resource = aws_sqs_queue.karpenter.arn
      }
    ]
  })
}

# ----------------------------------------------------------------------------
# 3. EVENTBRIDGE RULES (SPOT INTERRUPTION + REBALANCE + STATE CHANGE)
# ----------------------------------------------------------------------------
resource "aws_cloudwatch_event_rule" "spot_interruption" {
  name        = "${var.project_name}-karpenter-spot-interruption"
  description = "EC2 Spot Instance Interruption Warning"
  event_pattern = jsonencode({
    source      = ["aws.ec2"]
    detail-type = ["EC2 Spot Instance Interruption Warning"]
  })
}

resource "aws_cloudwatch_event_target" "spot_interruption" {
  rule      = aws_cloudwatch_event_rule.spot_interruption.name
  target_id = "sqs"
  arn       = aws_sqs_queue.karpenter.arn
}

resource "aws_cloudwatch_event_rule" "rebalance" {
  name        = "${var.project_name}-karpenter-rebalance"
  description = "EC2 Instance Rebalance Recommendation"
  event_pattern = jsonencode({
    source      = ["aws.ec2"]
    detail-type = ["EC2 Instance Rebalance Recommendation"]
  })
}

resource "aws_cloudwatch_event_target" "rebalance" {
  rule      = aws_cloudwatch_event_rule.rebalance.name
  target_id = "sqs"
  arn       = aws_sqs_queue.karpenter.arn
}

resource "aws_cloudwatch_event_rule" "state_change" {
  name        = "${var.project_name}-karpenter-state-change"
  description = "EC2 Instance State Change Notification"
  event_pattern = jsonencode({
    source      = ["aws.ec2"]
    detail-type = ["EC2 Instance State-change Notification"]
  })
}

resource "aws_cloudwatch_event_target" "state_change" {
  rule      = aws_cloudwatch_event_rule.state_change.name
  target_id = "sqs"
  arn       = aws_sqs_queue.karpenter.arn
}
