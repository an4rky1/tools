# Local Development Guide

## Архитектура

```
┌─────────────────────────────────────────────────────┐
│                    Docker Host                        │
│                                                        │
│  ┌──────────────┐  ┌────────────┐  ┌──────────────┐  │
│  │  MiniStack    │  │   Redis    │  │   Postgres   │  │
│  │  localhost    │  │ localhost  │  │  localhost   │  │
│  │    :4566      │  │   :6379    │  │    :5432     │  │
│  │               │  │            │  │              │  │
│  │  S3, KMS,     │  │  Реальный  │  │  Реальный    │  │
│  │  VPC, IAM,    │  │  Redis     │  │  Postgres 15 │  │
│  │  SQS, SES,    │  │  7-alpine  │  │  alpine      │  │
│  │  EKS (k3s),   │  │            │  │              │  │
│  │  ALB, RDS*    │  │            │  │              │  │
│  └──────┬───────┘  └────────────┘  └──────────────┘  │
│         │                                              │
│         │  ┌──────────────────────────────────┐        │
│         └──│        Terraform Apply            │        │
│            │  infra/environments/local/        │        │
│            │  → VPC, SGs, RDS*, ElastiCache*, │        │
│            │    S3                             │        │
│            └──────────────────────────────────┘        │
│                                                        │
│  ┌─────────────────────────────────────────────────┐   │
│  │              Kind Cluster                        │   │
│  │  nestjs-local (3 nodes, K8s v1.35)               │   │
│  │                                                   │   │
│  │  ┌───────────────────────────────────────────┐   │   │
│  │  │  Helm: infra-local (umbrella chart)        │   │   │
│  │  │  → ArgoCD, cert-manager, ingress-nginx,   │   │   │
│  │  │    metrics-server                          │   │   │
│  │  └───────────────────────────────────────────┘   │   │
│  └─────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────┘
```

> `*` — MiniStack эмулирует RDS и ElastiCache через API (возвращает endpoint). Реальные Postgres/Redis — отдельные контейнеры в той же сети.

## Запуск

### 1. MiniStack + Redis + Postgres

```bash
# Если используете отдельный ministack репозиторий:
cd ~/projects/ministack
docker compose up -d

# Или через шаблон:
cd ~/projects/devops
docker compose -f docker/ministack/docker-compose.yml up -d
```

### 2. Terraform

```bash
cd infra/environments/local
terraform init
terraform apply -auto-approve
```

### 3. Kind (K8s)

```bash
kind get clusters
# Должен быть: nestjs-local

# Если нет — создать:
kind create cluster --config kubernetes/kind/cluster.yaml --name nestjs-local

# Установить umbrella chart:
helm upgrade --install infra-local kubernetes/helm/infrastructure \
  --namespace infra-local --create-namespace \
  -f kubernetes/helm/infrastructure/values-local.yaml
```

## Проверка

### Terraform

```bash
cd infra/environments/local
terraform plan
# Должен показать: 0 to add, 0 to destroy
# (допустимы мелкие in-place updates для tags)

terraform state list | wc -l
# Должен быть: 26 resources
```

### MiniStack Health

```bash
curl http://localhost:4566/_ministack/health
# 67+ сервисов в статусе "available"
```

### Postgres

```bash
docker exec ministack-postgres psql -U admin -d mydb -c '\l'
# Должны быть БД: mydb, postgres, template0, template1
```

### Redis

```bash
docker exec ministack-redis redis-cli PING
# Ответ: PONG
```

### S3

```bash
AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test \
aws s3api list-buckets --endpoint-url http://localhost:4566 --region us-east-1
# Должен быть: nestjs-microservices-local-artifacts-123456789012
```

### Kind / K8s

```bash
kubectl --context kind-nestjs-local get nodes
# 3 nodes: 1 control-plane, 2 workers

kubectl --context kind-nestjs-local -n infra-local get pods
# ArgoCD, cert-manager, ingress-nginx — все Running
```

## Что НЕ работает

- **MSK/Kafka** — MiniStack не поддерживает. Для локальной разработки нужен отдельный Redpanda/Kafka контейнер.
- **ElastiCache ReplicationGroup** — MiniStack создаёт Redis, но `DescribeCacheClusters` для member clusters возвращает 404. В `local/` используем `aws_elasticache_cluster` вместо RG.
- **CloudFront, Route53, ECR** — реализованы в MiniStack, но не используются в `local/main.tf`.

## Проблемы и решения

### Terraform ошибка "CacheClusterNotFound"
Причина: `aws_elasticache_replication_group` вызывает `DescribeCacheClusters`, который MiniStack не поддерживает для member clusters.
Решение: используется `aws_elasticache_cluster` вместо RG.

### S3 ошибка "Checksum algorithm not supported"
Причина: новая AWS CLI (>=2.17) использует CRC64NVME, MiniStack не поддерживает.
Решение: использовать `--checksum-algorithm SHA256` или более старую AWS CLI.

### MiniStack restart сбросил состояние
Terraform state хранит ID ресурсов, но MiniStack их забыл.
Решение: `terraform apply -auto-approve` — пересоздаст всё.

### Postgres не отвечает
Проверить:
```bash
docker logs ministack-postgres
docker inspect ministack-postgres --format '{{.State.Health.Status}}'
```
