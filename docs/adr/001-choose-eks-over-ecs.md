# ADR-001: Выбор Amazon EKS вместо ECS

## Статус
Accepted

## Контекст
Перед нами стоял выбор managed-оркестратора для контейнеров в AWS:
- **ECS** — проще, нативный AWS-сервис, меньше движущихся частей
- **EKS** — Kubernetes, сложнее, но стандарт индустрии

Микросервисная архитектура на NestJS требует:
- Service Mesh (Istio) для mTLS и observability
- Кастомные Admission Webhooks (OPA Gatekeeper, Kyverno)
- ArgoCD для GitOps
- Helm для шаблонизации деплоя

## Решение
Используем **EKS**.

## Последствия
- Полный контроль над control plane — можно ставить любой CNI (Cilium), Service Mesh, Admission Controllers
- Переносимость — при необходимости можно уйти в GKE/AKS без смены архитектуры
- Сложнее ECS — требует специалистов с K8s-экспертизой
- Дороже — платим за control plane ($0.10/час) + приходится держать больше инфраструктурных компонентов
