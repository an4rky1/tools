# Terraform Modules: ALB & S3

Эти модули обеспечивают внешний доступ к кластеру и безопасное хранение данных.

## Модуль ALB

Создает Internet-facing Application Load Balancer, готовый к интеграции с EKS через AWS Load Balancer Controller или классические NodePort сервисы.

- **Безопасность**: Выделенная Security Group, разрешающая трафик только к EKS Cluster SG.
- **HA**: Развертывание минимум в 2 публичных подсетях.
- **Health Checks**: Настроены на стандартный endpoint `/health`.

## Модуль S3

Создает бакет с применением строгих стандартов безопасности AWS.

- **Уникальность**: Имя бакета формируется как `${project}-${env}-${suffix}-${account_id}`.
- **Безопасность**: `public_access_block` включен на 100%. Шифрование через `aws:kms` с `bucket_key_enabled`.
- **Экономия**: Lifecycle правило для перевода старых версий в Glacier и их удаления.

## Пример использования

```hcl
module "alb" {
  source = "./modules/alb"

  project_name            = "nestjs-microservices"
  vpc_id                  = module.vpc.vpc_id
  public_subnet_ids       = module.vpc.public_subnet_ids
  cluster_security_group_id = module.eks.cluster_security_group_id
}

module "s3_artifacts" {
  source = "./modules/s3"

  project_name   = "nestjs-microservices"
  aws_account_id = "123456789012"
  environment    = "production"
  bucket_suffix  = "artifacts"
}
```
