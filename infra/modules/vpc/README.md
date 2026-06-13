# Terraform Module: VPC

Этот модуль создает базовую сетевую инфраструктуру AWS (VPC), оптимизированную для запуска EKS кластеров и управляемых сервисов (RDS, ElastiCache, MSK).

## Особенности

- Multi-AZ архитектура (по умолчанию 3 зоны доступности).
- Автоматическое тегирование для совместимости с **AWS Load Balancer Controller** (`kubernetes.io/role/elb` и `internal-elb`).
- Включенный DNS хостинг и поддержка DNS (требование EKS).
- Gateway VPC Endpoint для S3 (бесплатный, безопасный доступ из приватных подсетей).
- Поддержка конфигурации с одним NAT Gateway (экономия) или HA (по одному на AZ).

## Пример использования

```hcl
module "vpc" {
  source = "./modules/vpc"

  project_name       = "nestjs-microservices"
  vpc_cidr           = "10.0.0.0/16"
  availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]
  cluster_name       = "nestjs-prod-eks"

  enable_nat_gateway   = true
  single_nat_gateway   = true # Установите в false для полноценного HA (создаст 3 NAT GW)

  common_tags = {
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}
```
