# Чеклист безопасности (Security Checklist)

Используйте этот чеклист перед развертыванием в production или при аудите системы.

## 🔒 Инфраструктура (Terraform)

- [ ] Все S3 бакеты имеют `block_public_access = true`.
- [ ] RDS и ElastiCache развернуты только в приватных подсетях.
- [ ] Security Groups не содержат правил `0.0.0.0/0` для портов БД (5432, 6379).
- [ ] Включено шифрование EBS, RDS, ElastiCache и S3 (KMS).
- [ ] Включен GuardDuty и Security Hub во всех регионах.

## ☸️ Kubernetes

- [ ] Pod Security Standards установлены в режим `restricted` для всех рабочих неймспейсов.
- [ ] Service Accounts имеют `automountServiceAccountToken: false`, если не требуется.
- [ ] Network Policies реализуют принцип Default Deny.
- [ ] Образы контейнеров не используют тег `latest` и сканируются через Trivy в CI/CD.

## 🔄 CI/CD

- [ ] GitHub Actions workflows защищены от `pull_request_target` уязвимостей.
- [ ] Секреты хранятся в GitHub Secrets или AWS Secrets Manager, а не в коде.
- [ ] Включен Branch Protection Rule для ветки `main` (требуется 2 аппрува, статусные проверки).
