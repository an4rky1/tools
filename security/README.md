# Security Module

Этот каталог содержит конфигурации и скрипты для обеспечения безопасности инфраструктуры и приложений на всех этапах жизненного цикла (Shift-Left Security).

## 📂 Структура

- `terraform/`: Модули безопасности AWS (WAF, GuardDuty, KMS, Security Hub).
- `kubernetes/`: Манифесты безопасности K8s (Network Policies, RBAC, Pod Security, Falco).
- `policies/`: OPA/Gatekeeper Rego-политики для Admission Control.
- `scanning/`: Конфигурации и скрипты для Trivy, Checkov и SonarQube.
- `scripts/`: Утилиты для аудита RBAC и ротации секретов.

## 🛡️ Принципы безопасности

1. **Default Deny**: Сетевые политики и IAM роли настроены на запрет всего, что не разрешено явно.
2. **Least Privilege**: Сервисы получают только те права, которые необходимы для их функционирования.
3. **Shift-Left**: Сканирование уязвимостей и misconfigurations интегрировано в CI/CD пайплайн до этапа деплоя.
4. **Auditability**: Все исключения из правил безопасности (`.trivyignore`, `.checkov.yaml`) требуют явного обоснования и даты истечения срока действия.

## 🚀 Быстрый старт (Сканирование)

### 1. Сканирование Docker-образа

```bash
make scan-trivy-image IMAGE=nestjs-service:latest
```
