# План аварийного восстановления (Disaster Recovery)

Этот документ описывает процедуры восстановления системы в случае критического сбоя в AWS.

## 1. Цели восстановления (RTO / RPO)

- **RTO (Recovery Time Objective)**: 2 часа (время восстановления работы сервиса).
- **RPO (Recovery Point Objective)**: 15 минут (максимальная потеря данных, определяется интервалом бэкапов RDS и MSK).

## 2. Сценарий: Полный отказ региона AWS (Region Failure)

1. **Переключение DNS**: Обновите записи Route53 в резервном регионе (если настроена Multi-Region архитектура).
2. **Восстановление RDS**:

   ```bash
   aws rds restore-db-instance-from-db-snapshot \
     --db-instance-identifier nestjs-prod-restore \
     --db-snapshot-identifier nestjs-microservices-prod-final-snapshot \
     --availability-zone us-east-1b
   ```
