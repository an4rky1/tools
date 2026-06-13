# Cluster Autoscaler Infrastructure Chart Values

Автоматически добавляет или удаляет узлы в EKS Node Group в зависимости от потребности подов в ресурсах.

## Особенности

- **Auto Discovery**: Автоматически находит Auto Scaling Group по тегу `k8s.io/cluster-autoscaler/enabled` и имени кластера.
- **IRSA**: Использует IAM роль для вызовов API Autoscaling.
- **Оптимизация затрат**: Настроены агрессивные, но безопасные таймауты для масштабирования вниз (`scale-down-unneeded-time: "2m"`).
