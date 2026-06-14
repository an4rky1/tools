# ============================================================================
# МОДУЛЬ: IAM - ОСНОВНЫЕ РЕСУРСЫ (IRSA)
# ОПИСАНИЕ: Создание IAM ролей с доверенными отношениями (trust policies) для EKS Service Accounts
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Least Privilege (минимальные необходимые права)
# ============================================================================

# ----------------------------------------------------------------------------
# 1. IRSA РОЛЬ: AWS Load Balancer Controller
# ОПИСАНИЕ: Позволяет контроллеру управлять AWS ALB/NLB ресурсами от имени кластера
# ----------------------------------------------------------------------------
resource "aws_iam_role" "alb_controller" {
  name = "${var.project_name}-alb-controller-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = var.oidc_provider_arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(var.oidc_provider_url, "https://", "")}:sub" = "system:serviceaccount:kube-system:aws-load-balancer-controller"
            "${replace(var.oidc_provider_url, "https://", "")}:aud" = "sts.amazonaws.com"
          }
        }
      }
    ]
  })

  tags = merge(var.common_tags, { Name = "${var.project_name}-alb-controller-role" })
}

# Политика для ALB Controller (упрощенная базовая версия, в production можно расширить)
resource "aws_iam_role_policy" "alb_controller_policy" {
  name = "${var.project_name}-alb-controller-policy"
  role = aws_iam_role.alb_controller.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "iam:CreateServiceLinkedRole",
          "ec2:DescribeAccountAttributes",
          "ec2:DescribeAddresses",
          "ec2:DescribeInternetGateways",
          "ec2:DescribeVpcs",
          "ec2:DescribeSubnets",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeInstances",
          "elasticloadbalancing:DescribeLoadBalancers",
          "elasticloadbalancing:DescribeTargetGroups",
          "elasticloadbalancing:DescribeTargetHealth",
          "elasticloadbalancing:ModifyTargetGroup",
          "elasticloadbalancing:ModifyTargetGroupAttributes",
          "elasticloadbalancing:RegisterTargets",
          "elasticloadbalancing:DeregisterTargets"
        ]
        Resource = "*"
      }
    ]
  })
}

# ----------------------------------------------------------------------------
# 2. IRSA РОЛЬ: External Secrets Operator (AWS Secrets Manager)
# ОПИСАНИЕ: Позволяет подам читать секреты из AWS Secrets Manager
# ----------------------------------------------------------------------------
resource "aws_iam_role" "external_secrets" {
  name = "${var.project_name}-external-secrets-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = var.oidc_provider_arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(var.oidc_provider_url, "https://", "")}:sub" = "system:serviceaccount:external-secrets:external-secrets"
            "${replace(var.oidc_provider_url, "https://", "")}:aud" = "sts.amazonaws.com"
          }
        }
      }
    ]
  })

  tags = merge(var.common_tags, { Name = "${var.project_name}-external-secrets-role" })
}

resource "aws_iam_role_policy" "external_secrets_policy" {
  name = "${var.project_name}-external-secrets-policy"
  role = aws_iam_role.external_secrets.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetResourcePolicy",
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret",
          "secretsmanager:ListSecretVersionIds"
        ]
        # В production рекомендуется ограничить Resource конкретным ARN префиксом, например:
        # Resource = "arn:aws:secretsmanager:${data.aws_region.current.name}:${var.aws_account_id}:secret:${var.project_name}/*"
        Resource = "arn:aws:secretsmanager:*:${var.aws_account_id}:secret:${var.project_name}/*"
      }
    ]
  })
}

# ----------------------------------------------------------------------------
# 3. IRSA РОЛЬ: Cluster Autoscaler
# ОПИСАНИЕ: Позволяет autoscaler-у управлять Auto Scaling Group узлами EKS
# ----------------------------------------------------------------------------
resource "aws_iam_role" "cluster_autoscaler" {
  name = "${var.project_name}-cluster-autoscaler-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = var.oidc_provider_arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(var.oidc_provider_url, "https://", "")}:sub" = "system:serviceaccount:kube-system:cluster-autoscaler"
            "${replace(var.oidc_provider_url, "https://", "")}:aud" = "sts.amazonaws.com"
          }
        }
      }
    ]
  })

  tags = merge(var.common_tags, { Name = "${var.project_name}-cluster-autoscaler-role" })
}

resource "aws_iam_role_policy" "cluster_autoscaler_policy" {
  name = "${var.project_name}-cluster-autoscaler-policy"
  role = aws_iam_role.cluster_autoscaler.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "autoscaling:DescribeAutoScalingGroups",
          "autoscaling:DescribeAutoScalingInstances",
          "autoscaling:DescribeLaunchConfigurations",
          "autoscaling:DescribeTags",
          "autoscaling:SetDesiredCapacity",
          "autoscaling:TerminateInstanceInAutoScalingGroup"
        ]
        Resource = "*"
      }
    ]
  })
}

# ----------------------------------------------------------------------------
# 4. IRSA РОЛЬ: Karpenter Controller
# ОПИСАНИЕ: Позволяет Karpenter провижинить EC2 инстансы для подов
# ----------------------------------------------------------------------------
resource "aws_iam_role" "karpenter_controller" {
  name = "${var.project_name}-karpenter-controller-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = var.oidc_provider_arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(var.oidc_provider_url, "https://", "")}:sub" = "system:serviceaccount:karpenter:karpenter"
            "${replace(var.oidc_provider_url, "https://", "")}:aud" = "sts.amazonaws.com"
          }
        }
      }
    ]
  })

  tags = merge(var.common_tags, { Name = "${var.project_name}-karpenter-controller" })
}

resource "aws_iam_role_policy" "karpenter_controller" {
  name = "${var.project_name}-karpenter-controller-policy"
  role = aws_iam_role.karpenter_controller.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Resource = "*"
        Action = [
          "ec2:DescribeInstanceTypes",
          "ec2:DescribeInstanceOfferings",
          "ec2:DescribeSpotPriceHistory",
          "ec2:DescribeInstances",
          "ec2:DescribeImages",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeSubnets",
          "ec2:DescribeLaunchTemplates",
          "ec2:DescribeAvailabilityZones",
          "ssm:GetParameter"
        ]
      },
      {
        Effect = "Allow"
        Resource = "*"
        Action = [
          "ec2:RunInstances",
          "ec2:CreateFleet",
          "ec2:TerminateInstances",
          "ec2:CreateTags",
          "ec2:CreateLaunchTemplate",
          "iam:PassRole"
        ]
      },
      {
        Effect = "Allow"
        Resource = "arn:aws:iam::${var.aws_account_id}:role/${var.project_name}-karpenter-node"
        Action = "iam:PassRole"
      }
    ]
  })
}
