# ArgoCD Infrastructure Chart Values

Этот файл содержит конфигурацию для развертывания ArgoCD в режиме High Availability.

## Особенности

- **HA**: 2 реплики `server` и `repoServer` для отказоустойчивости.
- **Безопасность**: Анонимный доступ отключен (`server.disable.auth: false`).
- **Наблюдаемость**: Включены метрики и `ServiceMonitor` для Prometheus.
- **Сеть**: Предполагается, что TLS терминируется на внешнем Load Balancer (ALB), поэтому используется флаг `--insecure` внутри кластера.

## Интеграция с IAM (IRSA)

Для доступа к приватным Git-репозиториям или S3 бакетам, добавьте аннотацию к ServiceAccount `argocd-repo-server` через `server.serviceAccount.annotations`.
