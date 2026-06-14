# Service Catalog Index

## Services
- **API** — NestJS API Gateway — единая точка входа, маршрутизация и аутентификация
- **Notification** — NestJS микросервис отправки уведомлений (email, SMS, push-уведомления)
- **Order** — NestJS микросервис управления заказами с событийно-ориентированной архитектурой через Kafka
- **User** — NestJS микросервис управления пользователями, ролями и аутентификацией

## Components
- **ArgoCD** — ArgoCD для GitOps-доставки приложений в Kubernetes
- **Helm** — Helm-чарты для развёртывания микросервисов и инфраструктурных компонентов
- **Terraform** — Модули Terraform для управления AWS-инфраструктурой (VPC, EKS, RDS, ElastiCache, MSK, ALB)

## Resources
- **ElastiCache** — AWS ElastiCache Redis — кэширование, сессии и очереди
- **MSK** — AWS MSK (Managed Streaming for Apache Kafka) — событийная шина для асинхронного взаимодействия сервисов
- **RDS** — AWS RDS PostgreSQL — основная база данных платформы
