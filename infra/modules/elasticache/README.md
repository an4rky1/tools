# Terraform Modules: Data Services (RDS, ElastiCache, MSK)

Эти модули обеспечивают развертывание управляемых сервисов данных с соблюдением best practices AWS: шифрование, приватные подсети, автоматическое масштабирование хранилища и мониторинг.

## Модуль RDS (PostgreSQL)

- **Версия**: 15.4 (настраивается).
- **Безопасность**: `storage_encrypted = true`, доступ только через переданный Security Group.
- **Надежность**: Поддержка `multi_az` и `backup_retention_period`.
- **Оптимизация**: Параметр `idle_in_transaction_session_timeout` предотвращает блокировки.

## Модуль ElastiCache (Redis)

- **Архитектура**: Используется `aws_elasticache_replication_group` для поддержки Multi-AZ и автоматического failover.
- **Безопасность**: `transit_encryption_enabled = true` и `at_rest_encryption_enabled = true`.
- **Политика памяти**: `maxmemory-policy = "allkeys-lru"` (оптимально для кэша NestJS).

## Модуль MSK (Kafka)

- **Аутентификация**: SASL/IAM (идеально интегрируется с EKS IRSA без управления сертификатами).
- **Шифрование**: KMS для данных на диске, TLS для передачи данных.
- **Мониторинг**: Встроенный Prometheus JMX и Node Exporter.

## Пример использования

```hcl
module "rds" {
  source = "./modules/rds"

  project_name             = "nestjs-microservices"
  vpc_id                   = module.vpc.vpc_id
  private_subnet_ids       = module.vpc.private_subnet_ids
  database_security_group_id = module.security_groups.rds_security_group_id

  # Переопределение для production:
  # instance_class = "db.r6g.large"
  # multi_az       = true
}

module "elasticache" {
  source = "./modules/elasticache"

  project_name            = "nestjs-microservices"
  vpc_id                  = module.vpc.vpc_id
  private_subnet_ids      = module.vpc.private_subnet_ids
  cache_security_group_id = module.security_groups.elasticache_security_group_id
}

module "msk" {
  source = "./modules/msk"

  project_name          = "nestjs-microservices"
  vpc_id                = module.vpc.vpc_id
  private_subnet_ids    = module.vpc.private_subnet_ids
  msk_security_group_id = module.security_groups.msk_security_group_id

  number_of_broker_nodes = 3 # Должно быть кратно количеству AZ
}
```
