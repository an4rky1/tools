# ============================================================================
# ОКРУЖЕНИЕ: DR (Disaster Recovery — Passive Standby)
# ОПИСАНИЕ: us-west-2 — минимальный кластер + RDS read replica + replicated S3
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Standby инфраструктура, replication данных из primary (us-east-1)
# ============================================================================

data "aws_region" "current" {}

# ----------------------------------------------------------------------------
# 1. СЕТЕВАЯ ИНФРАСТРУКТУРА
# ----------------------------------------------------------------------------
module "vpc" {
  source = "../../modules/vpc"

  project_name       = var.project_name
  vpc_cidr           = "10.1.0.0/16"
  availability_zones = ["us-west-2a", "us-west-2b"]
  cluster_name       = var.cluster_name
  enable_nat_gateway = true
  single_nat_gateway = true
  common_tags        = var.common_tags
}

# ----------------------------------------------------------------------------
# 2. EKS (минимальный, standby)
# ----------------------------------------------------------------------------
module "eks" {
  source = "../../modules/eks"

  project_name            = var.project_name
  cluster_name            = var.cluster_name
  cluster_version         = "1.30"
  vpc_id                  = module.vpc.vpc_id
  private_subnet_ids      = module.vpc.private_subnet_ids
  public_subnet_ids       = module.vpc.public_subnet_ids
  node_instance_type      = "t3.medium"
  node_group_desired_size = 1
  node_group_min_size     = 1
  node_group_max_size     = 3
  enable_fargate_profile  = false
  cluster_endpoint_public_access = false
  karpenter_node_role_arn = module.karpenter.node_role_arn
}

# ----------------------------------------------------------------------------
# 3. IAM (свои роли для DR региона)
# ----------------------------------------------------------------------------
module "iam" {
  source = "../../modules/iam"

  project_name      = var.project_name
  aws_account_id    = var.aws_account_id
  cluster_name      = var.cluster_name
  oidc_provider_url = module.eks.oidc_provider_url
  oidc_provider_arn = module.eks.oidc_provider_arn
  common_tags       = {}
}

module "security_groups" {
  source = "../../modules/security-groups"

  project_name              = var.project_name
  vpc_id                    = module.vpc.vpc_id
  cluster_security_group_id = module.eks.cluster_security_group_id
  common_tags               = {}
}

# ----------------------------------------------------------------------------
# 4. RDS READ REPLICA (из us-east-1)
# ----------------------------------------------------------------------------
data "aws_db_instance" "primary" {
  provider          = aws.primary
  db_instance_identifier = "${var.project_name}-postgres"
}

resource "aws_db_instance" "replica" {
  identifier = "${var.project_name}-postgres-dr"
  replicate_source_db = data.aws_db_instance.primary.arn

  instance_class        = var.db_instance_class
  vpc_security_group_ids = [module.security_groups.rds_security_group_id]
  db_subnet_group_name   = aws_db_subnet_group.dr.name
  storage_encrypted      = true
  multi_az               = false
  skip_final_snapshot    = true
  deletion_protection    = false

  tags = merge(var.common_tags, { Name = "${var.project_name}-postgres-dr" })
}

resource "aws_db_subnet_group" "dr" {
  name       = "${var.project_name}-dr-db-subnet-group"
  subnet_ids = module.vpc.private_subnet_ids
  tags       = var.common_tags
}

# ----------------------------------------------------------------------------
# 5. ALB (для приёма трафика при failover)
# ----------------------------------------------------------------------------
module "alb" {
  source = "../../modules/alb"

  project_name              = var.project_name
  vpc_id                    = module.vpc.vpc_id
  public_subnet_ids         = module.vpc.public_subnet_ids
  cluster_security_group_id = module.eks.cluster_security_group_id
  domain_name               = var.domain_name
  internal                  = false
}

# ----------------------------------------------------------------------------
# 6. Velero (DR бэкапы)
# ----------------------------------------------------------------------------
module "velero" {
  source = "../../modules/velero"

  project_name        = var.project_name
  aws_account_id      = var.aws_account_id
  oidc_provider_url   = module.eks.oidc_provider_url
  oidc_provider_arn   = module.eks.oidc_provider_arn
  backup_retention_days = 30
  common_tags         = {}
}

# ----------------------------------------------------------------------------
# 6. Karpenter (DR)
# ----------------------------------------------------------------------------
module "karpenter" {
  source = "../../modules/karpenter"

  project_name = var.project_name
  common_tags  = {}
}

# ----------------------------------------------------------------------------
# 7. S3 (только логи — данные реплицируются из primary)
# ----------------------------------------------------------------------------
module "s3_logs" {
  source = "../../modules/s3"

  project_name       = var.project_name
  aws_account_id     = var.aws_account_id
  environment        = var.environment
  bucket_suffix      = "logs"
  versioning_enabled = true
  common_tags        = {}
}
