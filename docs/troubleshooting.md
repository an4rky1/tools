````markdown
# Руководство по устранению неполадок (Troubleshooting)

Сборник наиболее частых проблем и способов их решения в инфраструктуре NestJS Microservices.

## 1. Kubernetes / EKS

### Проблема: Поды в состоянии `CrashLoopBackOff`

**Возможные причины**:

1. Ошибка в коде приложения (паника, необработанное исключение).
2. Нехватка памяти (OOMKilled).
3. Ошибка подключения к базе данных или Redis.

**Диагностика**:

```bash
# Проверить причину завершения контейнера
kubectl describe pod <pod-name> -n nestjs-production | grep -A 5 "Last State"

# Посмотреть логи предыдущего упавшего контейнера
kubectl logs <pod-name> -n nestjs-production --previous
```
````
