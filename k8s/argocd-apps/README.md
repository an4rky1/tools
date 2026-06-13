# ArgoCD App of Apps Helm Chart

Реализует паттерн "App of Apps" для декларативного управления всем кластером Kubernetes через единый Git-репозиторий.

## 🏗 Архитектура

1. **Root Application** (`app-of-apps.yaml`): Указывает на этот чарт. Синхронизируется один раз вручную.
2. **AppProject** (`project.yaml`): Определяет границы безопасности (репозитории, неймспейсы, запрещённые ресурсы).
3. **Child Applications** (`application.yaml`): Генерируются циклом из `values.yaml`. Каждый отвечает за свой сервис или инфраструктурный компонент.

## 📥 Ключевые параметры (values.yaml)

```yaml
global:
  repoURL: "https://github.com/your-org/nestjs-microservices.git"
  targetRevision: "HEAD"

applications:
  - name: "nestjs-api-gateway"
    namespace: "nestjs-production"
    chart: "base-service"
    valuesFile: "values-production.yaml"
```

```

```
