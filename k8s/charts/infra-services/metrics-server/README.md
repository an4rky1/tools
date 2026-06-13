# Metrics Server Infrastructure Chart Values

Необходим для работы Horizontal Pod Autoscaler (HPA) и команд `kubectl top`.

## Особенности

- **Сетевая связность**: Настроен на использование `InternalIP` узлов, что является стандартом для AWS EKS и VPC CNI.
- **Безопасность**: `kubelet-insecure-tls` установлен в `false`. Если в вашей среде самоподписанные сертификаты kubelet вызывают проблемы, измените на `true`, но это снижает безопасность.
