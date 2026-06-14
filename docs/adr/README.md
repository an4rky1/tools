# Architecture Decision Records (ADR)

Документирование ключевых архитектурных решений платформы.

## Что такое ADR?

ADR — короткий документ, фиксирующий **контекст**, **решение** и **последствия** архитектурного выбора.

## Шаблон

Каждый ADR следует формату [Michael Nygard](https://github.com/joelparkerhenderson/architecture-decision-record):

```markdown
# ADR-NNN: Название решения

## Статус
[Proposed | Accepted | Deprecated | Superseded by ADR-NNN]

## Контекст
Почему мы принимаем это решение?

## Решение
Что именно мы решили?

## Последствия
Что это даёт и с чем придётся мириться?
```

## Индекс

| # | Решение | Статус |
|---|---------|--------|
| 001 | Выбор EKS вместо ECS | Accepted |
| 002 | GitOps через ArgoCD | Accepted |
| 003 | Service Mesh на Istio | Accepted |
