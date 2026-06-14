# ADR-004: IaC — Terraform + Crossplane для разных слоёв

## Статус
Accepted

## Контекст
Для управления инфраструктурой нужен инструмент IaC.
Рассматривались стратегии:
- **Terraform only** — классика, зрелый пайплайн
- **Crossplane only** — всё через Kubernetes CRDs
- **Terraform + Crossplane** — Terraform для net-new инфры, Crossplane для self-service

Наша команда имеет Terraform-экспертизу. Разработчики хотят self-service.

## Решение
Гибридный подход:
- **Terraform** — provisioning инфраструктуры (первичное создание VPC, EKS, RDS, MSK)
- **Crossplane** — self-service для разработчиков (Claims на БД, топики Kafka)
- **Terragrunt** — управление remote state и окружениями

## Последствия
- Terraform остаётся source of truth для базовой инфры
- Crossplane даёт разработчикам kubectl-интерфейс без Terraform-экспертизы
- Два инструмента — выше когнитивная нагрузка на платформенную команду
