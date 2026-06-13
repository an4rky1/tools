# Сводка по интеграции модулей (Integration Summary)

Этот документ описывает, как все созданные модули взаимодействуют друг с другом, образуя единую production-ready платформу.

## 1. Поток данных инфраструктуры (Terraform → AWS)

1. **Фаза 1 (Infra)**: Модуль `vpc` создает изолированную сеть. Модуль `eks` разворачивает кластер в приватных подсетях этой VPC.
2. **Фаза 5 (Security)**: Модули `waf` и `shield` защищают ALB, созданный в Фазе 1. Модуль `kms` предоставляет ключи шифрования для RDS, EKS и S3.
3. **Фаза 1.5 (Environments)**: Окружение `production` связывает все модули, используя S3/DynamoDB для хранения state, гарантируя идемпотентность.

## 2. Поток доставки приложений (Git → EKS)

1. **Фаза 6 (Docker)**: Разработчик собирает образ через `docker/services/nestjs-base/Dockerfile` (multi-stage, non-root).
2. **Фаза 3 (CI/CD)**: GitHub Actions (`ci.yml`) запускает `trivy` и `checkov`. При успехе образ пушится в ECR (`build-push-docker`).
3. **Фаза 2 (Kubernetes)**: ArgoCD (`app-of-apps.yaml`) обнаруживает изменение в Git-репозитории и синхронизирует состояние кластера, применяя Helm-чарт `base-service`.
4. **Фаза 5 (K8s Security)**: OPA Gatekeeper и Network Policies гарантируют, что развертываемые поды соответствуют стандартам безопасности (нет `latest`, есть `limits`, default deny сеть).

## 3. Поток наблюдаемости (App → Monitoring)

1. **Фаза 4 (Observability)**: Приложение (инструментированное через `opentelemetry/instrumentation/nestjs.ts`) отправляет метрики и трейсы в `otel-collector`.
2. **Маршрутизация**: OTEL Collector перенаправляет метрики в `Prometheus`, трейсы в `Jaeger`, а логи (собранные `Promtail`) — в `Loki`.
3. **Визуализация и алертинг**: `Grafana` агрегирует данные через дашборды. При превышении порогов (например, 5xx ошибки > 5%) `Alertmanager` отправляет уведомление в Slack.

## 4. Локальная разработка (LocalStack ↔ AWS)

- Один и тот же код Terraform (`infra/modules/`) используется для обоих окружений.
- Различия инкапсулированы в `infra/environments/local/provider.tf` (endpoint overrides на `localhost:4566`) и `terraform.tfvars` (размеры инстансов `t3.micro` вместо `m5.xlarge`).
- Скрипт `docker/localstack/init-aws.sh` автоматически создает эмуляцию S3, Secrets Manager и DynamoDB при запуске `make setup-local`.
