# Base Service Helm Chart

Универсальный Helm-чарт для развертывания NestJS микросервисов в Amazon EKS.

## Особенности

- **Безопасность**: `readOnlyRootFilesystem`, `runAsNonRoot`, drop всех capabilities.
- **Надежность**: Liveness/Readiness пробы, PodDisruptionBudget, HPA.
- **Наблюдаемость**: Стандартные порты и метки для Prometheus scraping.
- **Сеть**: NetworkPolicy по принципу Default Deny с разрешением только от Ingress и DNS.
- **Интеграция**: Готовая поддержка IRSA через аннотации ServiceAccount.

## Установка

### Локальная разработка

```bash
helm install my-service ./base-service -f values-local.yaml
```
