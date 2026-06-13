# Infrastructure as Code (Terraform)

Этот каталог содержит полностью декларативную конфигурацию инфраструктуры AWS для микросервисной архитектуры NestJS.

## 🏗 Архитектура

- **Сеть**: Multi-AZ VPC с изолированными публичными и приватными подсетями.
- **Вычисления**: Amazon EKS с Managed Node Groups и поддержкой Fargate для системных компонентов.
- **Данные**:
  - PostgreSQL (RDS) с Multi-AZ и шифрованием.
  - Redis (ElastiCache) с репликацией и automatic failover.
  - Kafka (MSK) с аутентификацией IAM и шифрованием.
- **Безопасность**: IRSA (IAM Roles for Service Accounts), строгие Security Groups (Default Deny), KMS шифрование для всех данных.
- **Доступ**: Internet-facing ALB с интеграцией Route53 и ACM (SSL/TLS).

## 📂 Структура

```text
infra/
├── modules/           # Переиспользуемые Terraform модули (чистые, без привязки к окружению)
├── environments/      # Конфигурации конкретных окружений (local, production)
├── global/            # Глобальные ресурсы (ACM, Route53), не привязанные к VPC
├── scripts/           # Утилитарные bash-скрипты для обертки Terraform
├── Makefile           # Оркестрация команд (make init, plan, apply)
└── .terraform-version # Фиксация версии Terraform
```
