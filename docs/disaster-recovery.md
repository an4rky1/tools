# План аварийного восстановления (Disaster Recovery)

## 1. Архитектура Multi-Region

```
Route53 (Active-Passive Failover)
   │
   ├── PRIMARY (us-east-1) ◄── трафик в норме
   │     ├── EKS (nestjs-prod-eks)
   │     ├── RDS (PostgreSQL, Multi-AZ)
   │     ├── ElastiCache + MSK
   │     ├── ALB с health check (/health)
   │     ├── Velero (S3 бэкапы)
   │     └── S3 артефакты + логи
   │
   └── DR (us-west-2) ◄── трафик при failover
         ├── EKS (nestjs-dr-eks) — standby
         ├── RDS Read Replica (из us-east-1)
         ├── ALB (постоянно ready)
         ├── S3 логи
         └── S3 replicated bucket (Velero backup mirror)
```

## 2. Цели восстановления (RTO / RPO)

| Сценарий | RTO | RPO |
|----------|-----|-----|
| Сбой узла EKS | < 1 мин (Karpenter) | N/A |
| Сбой AZ | < 5 мин | N/A |
| Полный отказ региона (Automatic) | < 10 мин (Route53) | < 15 с (RDS WAL) |
| Полный отказ региона (Manual) | < 30 мин | < 24 ч (Velero) |

## 3. Инструменты

| Инструмент | Назначение | Хранилище |
|------------|------------|-----------|
| **Velero** | Бэкап Kubernetes + PV | S3 (nestjs-microservices-velero-backups-*) |
| **RDS Cross-Region Replica** | Read replica в us-west-2 для быстрого failover | AWS RDS |
| **Route53 Failover** | Health check + DNS failover | AWS Route53 |
| **S3 Replication** | Cross-region mirror бэкапов | S3 CRR |
| **Terraform state** | Состояние инфраструктуры | S3 + DynamoDB |
| **Karpenter** | Автомасштабирование узлов | AWS EC2 |

## 4. Развертывание DR

### Deploy DR инфраструктуры

```bash
cd infra/environments/dr
terraform init
terraform plan -out=tfplan
terraform apply tfplan

# Записать outputs для production:
# dr_alb_dns_name и dr_alb_zone_id
```

### Включить failover в production

```bash
cd infra/environments/production

# После получения DR outputs, добавить в terraform.tfvars:
# dr_enabled           = true
# dr_alb_dns_name      = "<из output DR>"
# dr_alb_zone_id       = "<из output DR>"

terraform plan -out=tfplan
terraform apply tfplan
```

## 5. Failover

### Автоматический failover (Route53 Health Check)

Route53 каждые 30с проверяет `/health` primary ALB. После 3 неудач (90с) — автоматически переключает DNS на DR регион.

### Ручной failover

```bash
# 1. Проверить RDS replica (промоутить если нужно)
aws rds promote-read-replica \
  --db-instance-identifier nestjs-microservices-postgres-dr \
  --region us-west-2

# 2. Переключить Istio gateway на DR
kubectl config use-context dr-eks
kubectl apply -f k8s/manifests/istio/gateway.yaml

# 3. Проверить health DR
curl -I https://api.example.com/health

# 4. Если Route53 не переключился сам — обновить DNS вручную
aws route53 change-resource-record-sets \
  --hosted-zone-id ZONE_ID \
  --change-batch '{
    "Changes": [{
      "Action": "UPSERT",
      "ResourceRecordSet": {
        "Name": "api.example.com.",
        "Type": "A",
        "SetIdentifier": "primary-us-east-1",
        "Failover": "PRIMARY",
        "AliasTarget": {
          "HostedZoneId": "'$DR_ALB_ZONE_ID'",
          "DNSName": "'$DR_ALB_DNS_NAME'",
          "EvaluateTargetHealth": true
        }
      }
    }]
  }'
```

### Обратный failover (восстановление primary)

```bash
# 1. Восстановить primary инфраструктуру
cd infra/environments/production
terraform apply

# 2. Переключить DNS обратно (вручную через Route53 консоль)
# или обновить Terraform и применить
terraform apply
```

## 6. Velero (Single Region)

### Установка

```bash
helm repo add vmware-tanzu https://vmware-tanzu.github.io/helm-charts
helm upgrade --install velero vmware-tanzu/velero \
  --namespace velero --create-namespace \
  --values k8s/charts/infrastructure/values.yaml \
  --set velero.enabled=true
```

### Бэкап / Восстановление

```bash
# Ручной бэкап
velero backup create --include-namespaces nestjs-production
velero backup create --include-namespaces monitoring

# Список бэкапов
velero backup get

# Восстановление неймспейса
velero restore create --from-backup <backup-name> \
  --namespace-mappings nestjs-production:nestjs-production-restore

# Восстановление конкретного ресурса
velero restore create --from-backup <backup-name> \
  --include-resources deployments --include-namespaces nestjs-production
```

## 7. Тестирование

### Ежемесячные тесты

```bash
# Тестовое восстановление в DR кластер
velero restore create --from-backup weekly-full-$(date +%Y%m%d) \
  --namespace-mappings nestjs-production:nestjs-dr-test

# Failover тест (DRY RUN)
aws route53 test-dns-answer \
  --hosted-zone-id ZONE_ID \
  --record-name api.example.com \
  --record-type A
```

### Chaos Engineering

```bash
# Отключить primary ALB health check endpoint
kubectl exec -n nestjs-production deploy/api-gateway -- kill -s SIGSTOP 1
# Через 90с Route53 должен переключить на DR
# После теста — восстановить
kubectl rollout restart -n nestjs-production deploy/api-gateway
```

## 8. RTO / RPO Compliance

- **Karpenter** auto-scaling: RTO < 1 мин
- **Route53 DNS failover**: RTO < 2 мин (авто) / < 15 мин (ручной)
- **RDS promote read replica**: RTO < 5 мин
- **RDS WAL replication**: RPO < 15 с
- **Полное восстановление региона**: RTO < 30 мин, RPO < 24 ч

## 2. Автоматический фейловер и ручное восстановление

Для автоматизации переключения можно использовать комбинацию AWS Lambda, Route53 health checks и Step Functions, либо воспользоваться готовыми решениями typu AWS CloudEndure или Zerto.

В качестве примера ручного (или полуавтоматического) фейловера предоставлен скрипт `scripts/dr-failover.sh`, который демонстрирует основные шаги:
- Повышение реплики RDS до главного экземпляра
- Обновление записи Route53 для указания на ALB в DR регионе
- Проверка кластера EKS в DR регионе

Запуск скрипта требует настроенного AWS CLI с правами на изменение RDS, Route53 и EKS.
