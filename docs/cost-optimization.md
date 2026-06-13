# Оптимизация затрат (Cost Optimization)

Рекомендации по снижению расходов на инфраструктуру NestJS Microservices без потери надежности.

## 1. Вычислительные ресурсы (EKS)

- **Spot Instances**: Для stateless микросервисов (например, worker-ноды) используйте Spot Instances с Node Termination Handler. Экономия до 70%.
- **Cluster Autoscaler**: Убедитесь, что `scale-down-unneeded-time` настроен агрессивно (например, 2-5 минут), чтобы быстро освобождать узлы в периоды низкой нагрузки.
- **Fargate**: Используйте Fargate для редко используемых сервисов (cron jobs, background workers), чтобы не платить за простаивающие EC2 инстансы.

## 2. Базы данных (RDS & ElastiCache)

- **Multi-AZ**: Отключайте Multi-AZ в окружениях `staging` и `local`.
- **Instance Right-sizing**: Регулярно проверяйте метрики CloudWatch (CPU, Memory). Если использование < 30%, уменьшите класс инстанса (например, с `r6g.large` до `r6g.xlarge` или `t3` серий для dev).
- **Storage**: Включите `max_allocated_storage` в RDS для автоматического масштабирования, начиная с минимально возможного значения (например, 20 ГБ).

## 3. Сеть и хранилище

- **NAT Gateway**: В `staging` используйте один NAT Gateway на все AZ (`single_nat_gateway = true`) или вообще замените его на NAT Instance для экономии.
- **S3 Lifecycle**: Настройте автоматический перевод старых логов и бэкапов в S3 Glacier Deep Archive через 30 дней.
