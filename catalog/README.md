# Service Catalog

Каталог компонентов платформы для интеграции с Developer Portal (Backstage/Port/Иное).

## Структура

```
catalog/
├── catalog-info.yaml          # Корневой Location — импортирует всё
├── domains/                   # Бизнес-домены
│   └── ecommerce.yaml
├── systems/                   # Системы (платформа + бизнес)
│   ├── platform.yaml
│   └── business.yaml
├── services/                  # Микросервисы (type: service)
│   ├── api-gateway/
│   ├── user-service/
│   ├── order-service/
│   └── notification-service/
├── components/                # Инфраструктурные компоненты (type: infrastructure)
│   ├── terraform-infra/
│   ├── helm-charts/
│   └── argo-cd/
└── resources/                 # Ресурсы (type: database / messaging)
    ├── rds-postgresql/
    ├── elasticache-redis/
    └── msk-kafka/
```

## Поддерживаемые порталы

| Платформа | Поддержка |
|-----------|-----------|
| Backstage | Полная — стандартный `catalog-info.yaml` |
| Port       | Конвертация через `scripts/catalog/port-converter.sh` |
| Atlassian Compass | Конвертация через `scripts/catalog/compass-converter.sh` |
