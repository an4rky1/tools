# ============================================================================
# ОКРУЖЕНИЕ: PRODUCTION - ОСНОВНАЯ КОНФИГУРАЦИЯ
# ОПИСАНИЕ: Сборка всех модулей инфраструктуры для production среды
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Высокая доступность, шифрование, строгий контроль доступа
# ============================================================================

# ----------------------------------------------------------------------------
# 1. ГЛОБАЛЬНЫЕ РЕСУРСЫ (DNS, SSL)
# ----------------------------------------------------------------------------
module "acm" {
  source = "../../global/acm"

  project_name = var.project_name
  domain_name  = var.domain_name
}

module "route53" {
  source = "../../global/route53"

  project_name = var.project_name
  domain_name  = var.domain_name
  alb_dns_name = module.alb.alb_dns_name
  alb_zone_id  = module.alb.alb_zone_id
}

# ----------------------------------------------------------------------------
# 2. СЕТЕВАЯ ИНФРАСТРУКТУРА
# ----------------------------------------------------------------------------
module "vpc" {
  source = "../../modules/vpc"

  project_name       = var.project_name
  vpc_cidr           = "10.0.0.0/16"
  availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"] # Multi-AZ
  cluster_name       = var.cluster_name
  enable_nat_gateway = true
  single_nat_gateway = false # Создаем по одному NAT GW на каждую AZ для HA
  common_tags        = {}    # Используем default_tags провайдера
}

# ----------------------------------------------------------------------------
# 3. ВЫЧИСЛИТЕЛЬНЫЕ РЕСУРСЫ (EKS)
# ----------------------------------------------------------------------------
module "eks" {
  source = "../../modules/eks"

  project_name            = var.project_name
  cluster_name            = var.cluster_name
  cluster_version         = "1.28"
  vpc_id                  = module.vpc.vpc_id
  private_subnet_ids      = module.vpc.private_subnet_ids
  public_subnet_ids       = module.vpc.public_subnet_ids
  node_instance_type      = var.node_instance_type
  node_group_desired_size = var.node_group_desired_size
  node_group_min_size     = var.node_group_min_size
  node_group_max_size     = var.node_group_max_size
  enable_fargate_profile  = true # Включаем Fargate для системных подов в prod
  common_tags             = {}
}

# ----------------------------------------------------------------------------
# 4. БЕЗОПАСНОСТЬ И ДОСТУП (IAM + SG)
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
# 5. СЕРВИСЫ ДАННЫХ (RDS, ElastiCache, MSK)
# ----------------------------------------------------------------------------
module "rds" {
  source = "../../modules/rds"

  project_name               = var.project_name
  vpc_id                     = module.vpc.vpc_id
  private_subnet_ids         = module.vpc.private_subnet_ids
  database_security_group_id = module.security_groups.rds_security_group_id
  db_name                    = "nestjs_db"
  db_username                = "nestjs_admin"
  # В production пароль ДОЛЖЕН браться из AWS Secrets Manager, а не хардкодиться
  # db_password = data.aws_secretsmanager_secret_version.db_password.secret_string
  db_password       = "GenerateAndStoreInSecretsManager!" # Placeholder для примера структуры
  instance_class    = var.db_instance_class
  engine_version    = "15.4"
  multi_az          = var.db_multi_az
  storage_allocated = 100
  common_tags       = {}
}

module "elasticache" {
  source = "../../modules/elasticache"

  project_name            = var.project_name
  vpc_id                  = module.vpc.vpc_id
  private_subnet_ids      = module.vpc.private_subnet_ids
  cache_security_group_id = module.security_groups.elasticache_security_group_id
  node_type               = var.cache_node_type
  cluster_mode_enabled    = false # Replication group с automatic failover
  common_tags             = {}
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
  common_tags            = {}
}

# ----------------------------------------------------------------------------
# 6. ПЕРИФЕРИЯ (ALB, S3)
# ----------------------------------------------------------------------------
module "alb" {
  source = "../../modules/alb"

  project_name              = var.project_name
  vpc_id                    = module.vpc.vpc_id
  public_subnet_ids         = module.vpc.public_subnet_ids
  cluster_security_group_id = module.eks.cluster_security_group_id
  domain_name               = var.domain_name
  internal                  = false
  common_tags               = {}
}

module "s3_artifacts" {
  source = "../../modules/s3"

  project_name       = var.project_name
  aws_account_id     = var.aws_account_id
  environment        = var.environment
  bucket_suffix      = "artifacts"
  versioning_enabled = true # Обязательно для production
  common_tags        = {}
}

module "s3_logs" {
  source = "../../modules/s3"

  project_name       = var.project_name
  aws_account_id     = var.aws_account_id
  environment        = var.environment
  bucket_suffix      = "logs"
  versioning_enabled = true
  common_tags        = {}
}
