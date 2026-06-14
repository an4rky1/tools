# 🚀 NestJS Microservices DevOps Template

Production-ready, fully automated infrastructure and deployment template for NestJS microservices running on Amazon EKS.

## 📋 Оглавление

- [Быстрый старт](#быстрый-старт)
- [Архитектура](#архитектура)
- [Структура репозитория](#структура-репозитория)
- [Новые возможности v2.0](#новые-возможности-v20)
- [Документация](#документация)

## 🚀 Быстрый старт

### Локальная разработка

```bash
# 1. Клонирование и установка хуков
git clone https://github.com/nestjs-microservices/infra.git
cd infra
make pre-commit-install

# 2. Запуск локального окружения (LocalStack + Minikube)
make setup-local

# 3. Валидация и тесты
make validate-all
make test
```

## 📂 Структура репозитория

```
devops/
├── .github/               # CI/CD пайплайны и GitHub Actions
├── catalog/               # 🆕 Developer Portal (Backstage/Port)
│   ├── catalog-info.yaml  # Корневой Location
│   ├── services/          # Микросервисы
│   ├── components/        # Инфраструктурные компоненты
│   ├── resources/         # Ресурсы (БД, очереди)
│   ├── systems/           # Системы
│   └── domains/           # Бизнес-домены
├── docker/                # Локальная разработка (LocalStack, Minikube)
├── docs/                  # Документация
│   └── adr/               # 🆕 Architecture Decision Records
├── infra/                 # Terraform — AWS инфраструктура
├── k8s/                   # Kubernetes — Helm, ArgoCD, манифесты
├── monitoring/            # Observability (Prometheus, Grafana, Loki, Jaeger)
├── platform/              # 🆕 Crossplane — Platform Orchestration
│   └── crossplane/        # XRD, Compositions, Claims
├── scripts/               # Утилитарные bash-скрипты
├── secrets/               # 🆕 Централизованное управление секретами
│   ├── external-secrets/  # External Secrets Operator
│   ├── sops/              # SOPS-шифрование
│   ├── vault/             # HashiCorp Vault
│   └── templates/         # Шаблоны
├── security/              # Security — политики, сканирование, Falco
├── tests/                 # 🆕 Инфраструктурные тесты
│   ├── terraform/         # Terratest (Go)
│   ├── kubernetes/        # Conftest (OPA)
│   ├── security/          # OPA Unit-тесты
│   └── integration/       # LocalStack интеграционные тесты
├── .editorconfig          # 🆕 Единый стиль кодирования
├── .markdownlint.json     # 🆕 Линтер Markdown
├── .prettierrc.json       # 🆕 Prettier
├── .terraform-docs.yml    # 🆕 Terraform docs config
├── .trivyignore           # 🆕 Trivy-исключения
├── .yamllint.yml          # 🆕 YAML-линтер
├── renovate.json          # 🆕 Renovate — обновление зависимостей
├── Makefile               # Оркестратор команд
└── init.sh                # Генератор структуры проекта
```

## 🆕 Новые возможности v2.0

| Возможность | Назначение |
|---|---|
| **Service Catalog** (`catalog/`) | Backstage/Port совместимый каталог всех компонентов платформы |
| **Platform Orchestration** (`platform/`) | Crossplane Compositions для self-service инфраструктуры |
| **Secrets Management** (`secrets/`) | External Secrets + SOPS + Vault под одной крышей |
| **Infrastructure Tests** (`tests/`) | Terratest, Conftest, OPA — тесты на все слои |
| **ADR** (`docs/adr/`) | Architecture Decision Records — фиксация решений |
| **Renovate** | Автоматическое обновление зависимостей (замена Dependabot) |
| **Root конфиги** | EditorConfig, Prettier, yamllint, markdownlint, terraform-docs |

## 🛠️ Основные команды

```bash
make help                # Список всех команд
make lint                # yamllint + markdownlint
make test                # Все тесты
make test-kubernetes     # Conftest (Helm)
make test-security       # OPA unit-тесты
make test-integration    # LocalStack
make test-terraform      # Terratest
make catalog-validate    # Валидация catalog-info.yaml
make secrets-validate    # Проверка SOPS-секретов
make docs-adr            # Список ADR
```

## Документация

- [Архитектура](docs/architecture.md)
- [Onboarding](docs/onboarding.md)
- [Disaster Recovery](docs/disaster-recovery.md)
- [Security Checklist](docs/security-checklist.md)
- [ADR](docs/adr/)
