# ArgoCD App of Apps Helm Chart

Этот чарт реализует паттерн "App of Apps" для декларативного управления всем кластером Kubernetes через ArgoCD.

## Особенности

- **AppProject**: Строгие ограничения безопасности (источники, неймспейсы, запрещенные ресурсы).
- **Автоматизация**: Все приложения настроены на `auto-sync`, `prune` (удаление мусора) и `selfHeal` (исправление дрейфа).
- **Гибкость**: Поддержка переопределения `valuesFile` и `extraValues` для каждого микросервиса.
- **Server-Side Apply**: Включен для корректной работы с большими CRD (например, Prometheus, ArgoCD).

## Архитектура

1. `app-of-apps.yaml` (Root Application) указывает на этот репозиторий.
2. При синхронизации он создает `AppProject` и список `Application` из `values.yaml`.
3. Каждое `Application` самостоятельно синхронизирует свой Helm-чарт из этого же репозитория.

## Установка (Bootstrap)

После первоначальной установки ArgoCD, выполните команду для bootstrap кластера:

```bash
# Для production
kubectl apply -f - <<EOF
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: argocd-root-app
  namespace: argocd
spec:
  project: default
  source:
    repoURL: https://github.com/nestjs-microservices/infra.git
    targetRevision: HEAD
    path: k8s/argocd-apps
    helm:
      valueFiles:
        - values-production.yaml
  destination:
    server: https://kubernetes.default.svc
    namespace: argocd
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
EOF
```
