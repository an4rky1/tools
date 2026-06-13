# Loki & Promtail Configuration

Этот каталог содержит конфигурацию для сбора и агрегации логов в кластере Kubernetes.

## Особенности

- **Loki**: Настроен в режиме `SimpleScalable` для баланса между простотой и производительностью.
- **Хранение**: Настроено на S3 (в production) с политикой ретенции 30 дней.
- **Promtail**: Работает как DaemonSet, собирает логи со всех контейнеров, парсит JSON-структуру логов NestJS и добавляет метки `level` и `trace_id` для корреляции с трейсами.

## Установка

```bash
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update

# Установка Loki
helm upgrade --install loki grafana/loki -n monitoring -f loki/values.yaml

# Установка Promtail
helm upgrade --install promtail grafana/promtail -n monitoring -f loki/promtail/values.yaml
```
