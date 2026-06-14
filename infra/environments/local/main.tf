# ============================================================================
# ОКРУЖЕНИЕ: LOCAL - ОСНОВНАЯ КОНФИГУРАЦИЯ
# ОПИСАНИЕ: Сборка всех модулей инфраструктуры в единый граф для LocalStack
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Модули не знают об окружении, все переопределения здесь
# ============================================================================

# ----------------------------------------------------------------------------
# 1. СЕТЕВАЯ ИНФРАСТРУКТУРА
# ----------------------------------------------------------------------------
module "vpc" {
  source = "../../modules/vpc"

  project_name       = var.project_name
  vpc_cidr           = "10.0.0.0/16"
  availability_zones = ["us-east-1a"] # Single AZ для локальной разработки
  cluster_name       = var.cluster_name
  enable_nat_gateway = true
  single_nat_gateway = true
  common_tags        = var.common_tags
}

# ----------------------------------------------------------------------------
# 2. ВЫЧИСЛИТЕЛЬНЫЕ РЕСУРСЫ (EKS)
# ----------------------------------------------------------------------------
module "eks" {
  source = "../../modules/eks"

  project_name            = var.project_name
  cluster_name            = var.cluster_name
  cluster_version         = "1.30"
  vpc_id                  = module.vpc.vpc_id
  private_subnet_ids      = module.vpc.private_subnet_ids
  public_subnet_ids       = module.vpc.public_subnet_ids
  node_instance_type      = var.node_instance_type
  node_group_desired_size = var.node_group_desired_size
  node_group_min_size     = var.node_group_min_size
  node_group_max_size     = var.node_group_max_size
  enable_fargate_profile           = false # Отключаем Fargate в local для скорости
  cluster_endpoint_public_access   = true
  common_tags                      = var.common_tags
}

# ----------------------------------------------------------------------------
# 3. БЕЗОПАСНОСТЬ И ДОСТУП (IAM + SG)
# ----------------------------------------------------------------------------
module "iam" {
  source = "../../modules/iam"

  project_name      = var.project_name
  aws_account_id    = var.aws_account_id
  cluster_name      = var.cluster_name
  oidc_provider_url = module.eks.oidc_provider_url
  oidc_provider_arn = module.eks.oidc_provider_arn
  common_tags       = var.common_tags
}

module "security_groups" {
  source = "../../modules/security-groups"

  project_name              = var.project_name
  vpc_id                    = module.vpc.vpc_id
  cluster_security_group_id = module.eks.cluster_security_group_id
  common_tags               = var.common_tags
}

# ----------------------------------------------------------------------------
# 4. СЕРВИСЫ ДАННЫХ (RDS, ElastiCache, MSK)
# ----------------------------------------------------------------------------
resource "random_password" "db" {
  length  = 24
  special = false
}

module "rds" {
  source = "../../modules/rds"

  project_name               = var.project_name
  vpc_id                     = module.vpc.vpc_id
  private_subnet_ids         = module.vpc.private_subnet_ids
  database_security_group_id = module.security_groups.rds_security_group_id
  db_name                    = "nestjs_db"
  db_username                = "nestjs_admin"
  db_password                = random_password.db.result
  instance_class             = var.db_instance_class
  multi_az                   = var.db_multi_az
  common_tags                = var.common_tags
}

module "elasticache" {
  source = "../../modules/elasticache"

  project_name            = var.project_name
  vpc_id                  = module.vpc.vpc_id
  private_subnet_ids      = module.vpc.private_subnet_ids
  cache_security_group_id = module.security_groups.elasticache_security_group_id
  node_type               = var.cache_node_type
  cluster_mode_enabled    = false
  common_tags             = var.common_tags
}

module "msk" {
  source = "../../modules/msk"

  project_name           = var.project_name
  vpc_id                 = module.vpc.vpc_id
  private_subnet_ids     = module.vpc.private_subnet_ids
  msk_security_group_id  = module.security_groups.msk_security_group_id
  kafka_version          = "3.5.1"
  broker_instance_type   = var.msk_broker_instance_type
  number_of_broker_nodes = var.msk_number_of_brokers
  common_tags            = var.common_tags
}

# ----------------------------------------------------------------------------
# 5. ПЕРИФЕРИЯ (ALB, S3)
# ----------------------------------------------------------------------------
module "alb" {
  source = "../../modules/alb"

  project_name              = var.project_name
  vpc_id                    = module.vpc.vpc_id
  public_subnet_ids         = module.vpc.public_subnet_ids
  cluster_security_group_id = module.eks.cluster_security_group_id
  domain_name               = "api.local.example.com"
  internal                  = false
  common_tags               = var.common_tags
}

module "s3_artifacts" {
  source = "../../modules/s3"

  project_name       = var.project_name
  aws_account_id     = var.aws_account_id
  environment        = var.environment
  bucket_suffix      = "artifacts"
  versioning_enabled = false # Отключаем версионирование в local для простоты
  common_tags        = var.common_tags
}
