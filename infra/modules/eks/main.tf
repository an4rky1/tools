# ============================================================================
# МОДУЛЬ: EKS - ОСНОВНЫЕ РЕСУРСЫ
# ОПИСАНИЕ: EKS Cluster, Managed Node Group, IAM Roles, OIDC Provider, Addons
# ВЕРСИЯ: 1.0.0
# ЗАВИСИМОСТИ: aws_vpc.main, aws_subnet.private
# ============================================================================

# ----------------------------------------------------------------------------
# 1. IAM РОЛЬ ДЛЯ EKS КЛАСТЕРА
# ----------------------------------------------------------------------------
resource "aws_iam_role" "eks_cluster" {
  name = "${var.project_name}-eks-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "eks.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(var.common_tags, { Name = "${var.project_name}-eks-cluster-role" })
}

# Привязка стандартной политики AmazonEKSClusterPolicy
resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.eks_cluster.name
}

# ----------------------------------------------------------------------------
# 2. EKS КЛАСТЕР
# ----------------------------------------------------------------------------
resource "aws_eks_cluster" "main" {
  name     = var.cluster_name
  version  = var.cluster_version
  role_arn = aws_iam_role.eks_cluster.arn

  vpc_config {
    subnet_ids              = concat(var.private_subnet_ids, var.public_subnet_ids)
    endpoint_private_access = true
    endpoint_public_access  = var.cluster_endpoint_public_access
  }

  # Включаем шифрование секретов через KMS (используем дефолтный ключ EKS для простоты модуля, 
  # в Phase 5.1 можно вынести в переменную customer_kms_key_arn)
  encryption_config {
    resources = ["secrets"]
    provider {
      key_arn = aws_kms_key.eks_secrets.arn
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy,
    aws_kms_key.eks_secrets
  ]

  tags = merge(var.common_tags, { Name = var.cluster_name })
}

# KMS ключ для шифрования секретов EKS (Production best practice)
resource "aws_kms_key" "eks_secrets" {
  description             = "KMS key for EKS secrets encryption in ${var.project_name}"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = merge(var.common_tags, { Name = "${var.project_name}-eks-secrets-kms" })
}

resource "aws_kms_alias" "eks_secrets_alias" {
  name          = "alias/${var.project_name}-eks-secrets"
  target_key_id = aws_kms_key.eks_secrets.key_id
}

# ----------------------------------------------------------------------------
# 3. IAM РОЛЬ ДЛЯ NODE GROUP (WORKER NODES)
# ----------------------------------------------------------------------------
resource "aws_iam_role" "eks_node_group" {
  name = "${var.project_name}-eks-node-group-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(var.common_tags, { Name = "${var.project_name}-eks-node-group-role" })
}

# Стандартные политики для worker nodes
resource "aws_iam_role_policy_attachment" "eks_worker_node_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       = aws_iam_role.eks_node_group.name
}

resource "aws_iam_role_policy_attachment" "eks_cni_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = aws_iam_role.eks_node_group.name
}

resource "aws_iam_role_policy_attachment" "ec2_container_registry_read_only" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role       = aws_iam_role.eks_node_group.name
}

# ----------------------------------------------------------------------------
# 4. MANAGED NODE GROUP
# ----------------------------------------------------------------------------
resource "aws_eks_node_group" "main" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = var.node_group_name
  node_role_arn   = aws_iam_role.eks_node_group.arn
  subnet_ids      = var.private_subnet_ids # Node Group размещаем только в приватных подсетях

  instance_types = [var.node_instance_type]

  scaling_config {
    desired_size = var.node_group_desired_size
    max_size     = var.node_group_max_size
    min_size     = var.node_group_min_size
  }

  # Разрешаем обновление узла с минимальным даунтаймом (1 узел за раз)
  update_config {
    max_unavailable = 1
  }

  labels = {
    role = "general-worker"
  }

  tags = merge(var.common_tags, { Name = var.node_group_name })

  depends_on = [
    aws_iam_role_policy_attachment.eks_worker_node_policy,
    aws_iam_role_policy_attachment.eks_cni_policy,
    aws_iam_role_policy_attachment.ec2_container_registry_read_only,
  ]
}

# ----------------------------------------------------------------------------
# 5. OIDC PROVIDER (Для IRSA - IAM Roles for Service Accounts)
# ----------------------------------------------------------------------------
data "tls_certificate" "eks" {
  url = aws_eks_cluster.main.identity[0].oidc[0].issuer
}

resource "aws_iam_openid_connect_provider" "eks" {
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.eks.certificates[0].sha1_fingerprint]
  url             = aws_eks_cluster.main.identity[0].oidc[0].issuer

  tags = merge(var.common_tags, { Name = "${var.cluster_name}-oidc-provider" })
}

# ----------------------------------------------------------------------------
# 6. EKS ADDONS (VPC CNI, CoreDNS, Kube-Proxy)
# ----------------------------------------------------------------------------
resource "aws_eks_addon" "vpc_cni" {
  cluster_name                = aws_eks_cluster.main.name
  addon_name                  = "vpc-cni"
  resolve_conflicts_on_update = "OVERWRITE"

  # Использование IAM роли для VPC CNI (best practice для IPv4/IPv6 и security groups for pods)
  # Примечание: роль создается в модуле IAM (Фаза 1.3), здесь оставляем базовую конфигурацию
  tags = merge(var.common_tags, { Name = "vpc-cni-addon" })
}

resource "aws_eks_addon" "coredns" {
  cluster_name                = aws_eks_cluster.main.name
  addon_name                  = "coredns"
  resolve_conflicts_on_update = "OVERWRITE"
  tags                        = merge(var.common_tags, { Name = "coredns-addon" })
}

resource "aws_eks_addon" "kube_proxy" {
  cluster_name                = aws_eks_cluster.main.name
  addon_name                  = "kube-proxy"
  resolve_conflicts_on_update = "OVERWRITE"
  tags                        = merge(var.common_tags, { Name = "kube-proxy-addon" })
}

# ----------------------------------------------------------------------------
# 7. FARGATE PROFILE (Опционально, для системных pod-ов)
# ----------------------------------------------------------------------------
resource "aws_eks_fargate_profile" "system" {
  count = var.enable_fargate_profile ? 1 : 0

  cluster_name           = aws_eks_cluster.main.name
  fargate_profile_name   = "${var.cluster_name}-system-fargate"
  pod_execution_role_arn = aws_iam_role.eks_fargate[0].arn
  subnet_ids             = var.private_subnet_ids

  selector {
    namespace = "kube-system"
    # Можно добавить labels для точного выбора, например, k8s-app = "kube-dns"
  }

  tags = merge(var.common_tags, { Name = "${var.cluster_name}-system-fargate" })
}

resource "aws_iam_role" "eks_fargate" {
  count = var.enable_fargate_profile ? 1 : 0
  name  = "${var.project_name}-eks-fargate-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "eks-fargate-pods.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "eks_fargate_policy" {
  count      = var.enable_fargate_profile ? 1 : 0
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSFargatePodExecutionRolePolicy"
  role       = aws_iam_role.eks_fargate[0].name
}

# ----------------------------------------------------------------------------
# 8. ACCESS ENTRY ДЛЯ KARPENTER NODE ROLE (EKS API v2)
# ----------------------------------------------------------------------------
resource "aws_eks_access_entry" "karpenter_node" {
  count = var.karpenter_node_role_arn != "" ? 1 : 0

  cluster_name  = aws_eks_cluster.main.name
  principal_arn = var.karpenter_node_role_arn
  type          = "EC2_LINUX"
}
