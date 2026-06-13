# Terraform Modules: IAM & Security Groups

Эти модули обеспечивают сетевую изоляцию и принцип наименьших привилегий (Least Privilege) для инфраструктуры NestJS микросервисов.

## Модуль IAM (IRSA)

Создает IAM роли с доверенными отношениями (Trust Policies) к OIDC провайдеру EKS. Это позволяет подам аутентифицироваться в AWS без использования статических ключей (Access Keys).

### Создаваемые роли

1. `alb-controller-role`: Для управления AWS Load Balancer.
2. `external-secrets-role`: Для чтения секретов из AWS Secrets Manager (с ограничением по префиксу `${project_name}/*`).
3. `cluster-autoscaler-role`: Для управления масштабированием Node Group.

## Модуль Security Groups

Реализует архитектуру "Default Deny". Группы безопасности для управляемых сервисов данных (RDS, ElastiCache, MSK) разрешают входящий трафик **исключительно** от `cluster_security_group_id` (внутренний SG кластера EKS).

### Создаваемые группы

1. `rds-sg`: Порт 5432 (PostgreSQL).
2. `elasticache-sg`: Порт 6379 (Redis).
3. `msk-sg`: Порты 9098 (IAM Auth) и 9094 (TLS) для Kafka.

## Пример использования

```hcl
module "iam" {
  source = "./modules/iam"

  project_name        = "nestjs-microservices"
  aws_account_id      = "123456789012"
  cluster_name        = module.eks.cluster_name
  oidc_provider_url   = module.eks.oidc_provider_url
  oidc_provider_arn   = module.eks.oidc_provider_arn
}

module "security_groups" {
  source = "./modules/security-groups"

  project_name            = "nestjs-microservices"
  vpc_id                  = module.vpc.vpc_id
  cluster_security_group_id = module.eks.cluster_security_group_id
}
```
