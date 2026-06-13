# Операционный Runbook (Playbook)

Этот документ содержит стандартные операционные процедуры для команды DevOps/SRE при управлении платформой NestJS Microservices.

## 1. Ежедневные проверки (Daily Health Check)

- [ ] Проверить дашборд **SLO/SLI** в Grafana: доступность API > 99.9%.
- [ ] Проверить **Alertmanager**: нет ли активных алертов уровня `critical`.
- [ ] Проверить **Cluster Autoscaler**: нет ли узлов в состоянии `NotReady`.
- [ ] Проверить **RDS Free Storage**: осталось ли более 20% свободного места.

## 2. Реагирование на инциденты (Incident Response)

### P1: Полная недоступность API (5xx ошибки > 10%)

1. **Диагностика**: Откройте дашборд "NestJS Application Overview" в Grafana.
2. **Проверка подов**: `kubectl get pods -n nestjs-production | grep -v Running`
3. **Проверка логов**: `kubectl logs -l app.kubernetes.io/name=api-gateway -n nestjs-production --tail=100`
4. **Действие**: Если поды в `CrashLoopBackOff`, проверьте нехватку ресурсов (OOMKilled) или ошибки подключения к БД. При необходимости выполните откат через ArgoCD:

   ```bash
   argocd app rollback nestjs-api-gateway-prod
   ```
