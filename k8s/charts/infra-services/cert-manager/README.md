# Cert-Manager Infrastructure Chart Values

Конфигурация для автоматической выдачи и обновления сертификатов Let's Encrypt.

## Особенности

- **CRDs**: Устанавливаются вместе с чартом (`installCRDs: true`).
- **HA**: 3 реплики каждого компонента (controller, webhook, cainjector) для отказоустойчивости.
- **Наблюдаемость**: Интеграция с Prometheus через ServiceMonitor.

## Примечание

Сами ресурсы `ClusterIssuer` (staging и production) создаются отдельно через манифесты или ArgoCD Application, чтобы отделить жизненный цикл оператора от его конфигурации.
