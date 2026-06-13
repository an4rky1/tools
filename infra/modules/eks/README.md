# Terraform Module: EKS

Этот модуль создает production-ready Amazon EKS кластер с управляемыми группами узлов (Managed Node Groups), необходимыми аддонами и OIDC провайдером для IRSA.

## Особенности

- **Безопасность**: Шифрование секретов (secrets) через выделенный KMS ключ.
- **Сеть**: Node Group размещается строго в приватных подсетях.
- **IRSA**: Автоматическое создание OIDC провайдера для привязки IAM ролей к Service Account-ам.
- **Аддоны**: Управление версиями `vpc-cni`, `coredns` и `kube-proxy` через `aws_eks_addon`.
- **Fargate**: Опциональная поддержка Fargate профилей для изоляции системных подов.

## Пример использования

```hcl
module "eks" {
  source = "./modules/eks"

  project_name       = "nestjs-microservices"
  cluster_name       = "nestjs-prod-eks"
  cluster_version    = "1.28"

  # Передаем выходы из модуля VPC
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  public_subnet_ids  = module.vpc.public_subnet_ids

  # Конфигурация Node Group (для production используйте m5.xlarge или m6i.xlarge)
  node_instance_type      = "m5.xlarge"
  node_group_desired_size = 3
  node_group_min_size     = 2
  node_group_max_size     = 6

  enable_fargate_profile = true

  common_tags = {
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}
```
