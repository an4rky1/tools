# Pod Security Standards (PSS)

Этот каталог содержит конфигурацию для применения встроенных в Kubernetes Pod Security Standards.

## Уровни безопасности

1. **privileged**: Без ограничений (используется только для системных компонентов, например, kube-system).
2. **baseline**: Минимальные ограничения (запрещены известные эскалации привилегий).
3. **restricted**: Строгие ограничения (требует `runAsNonRoot`, `readOnlyRootFilesystem`, drop всех capabilities).

## Применение

В нашем шаблоне неймспейс `nestjs-production` помечен лейблом `pod-security.kubernetes.io/enforce: restricted`.
Это означает, что любой под, не соответствующий этим требованиям (например, запускающийся от root), будет отклонен API-сервером Kubernetes.
