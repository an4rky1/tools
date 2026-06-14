# NestJS Microservices Platform

Production-ready, fully automated infrastructure and deployment template for NestJS microservices running on Amazon EKS.

## Быстрый старт

```bash
# Установка инструментов
mise install

# Локальная разработка
make setup-local

# Валидация кода
make validate-all
make test

# Сборка документации
mkdocs serve
```

## Обзор

- **IaC**: Terraform + Crossplane
- **GitOps**: ArgoCD
- **Service Mesh**: Istio (mTLS STRICT)
- **Observability**: Prometheus + Grafana + Loki + Jaeger + OpenTelemetry
- **Security**: OPA Gatekeeper, Kyverno, Falco, Trivy, Checkov
- **Secrets**: External Secrets Operator + SOPS + Vault

## Навигация

- [Архитектура](architecture.md)
- [Onboarding](onboarding.md)
- [Disaster Recovery](disaster-recovery.md)
- [Security Checklist](security-checklist.md)
- [ADR](adr/)
