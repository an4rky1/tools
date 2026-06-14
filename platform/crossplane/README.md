# Crossplane — Platform Orchestration

Управление инфраструктурой через декларативные Kubernetes CRDs с помощью Crossplane.

## Архитектура

```
platform/crossplane/
├── provider.yaml             # Провайдеры (AWS, K8s, Helm)
├── provider-config.yaml      # Конфигурация провайдеров (IRSA)
├── definitions/              # CompositeResourceDefinition (XRD)
│   ├── xpostgresql.yaml      # XRD: PostgreSQLDatabase
│   ├── xredis.yaml           # XRD: RedisCluster
│   └── xkafka.yaml           # XRD: KafkaCluster
├── compositions/             # Composition — сборка ресурсов
│   ├── postgresql.yaml       # RDS: SG + SubnetGroup + ParamGroup + Instance
│   ├── redis.yaml            # ElastiCache: SG + SubnetGroup + ReplicationGroup
│   └── kafka.yaml            # MSK: SG + Cluster + Configuration
└── claims/                   # Примеры Claims (запросы разработчиков)
    └── postgresql-claim.yaml # Пример: user-service-db
```

## Принцип работы

1. **Provider** — устанавливает провайдер (`provider-aws-rds` и т.д.)
2. **ProviderConfig** — настраивает аутентификацию (IRSA через OIDC)
3. **XRD** — определяет API (какие поля можно указать)
4. **Composition** — собирает ресурсы из примитивов провайдера
5. **Claim** — разработчик создаёт Claim → Crossplane создаёт Composition → провайдер создаёт ресурсы в AWS

## Преимущества перед Terraform

- Нативный Kubernetes-интерфейс (kubectl apply, GitOps через ArgoCD)
- Self-service для разработчиков через Claims
- Единая платформа для IaC и приложений
