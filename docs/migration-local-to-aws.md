# Руководство по миграции: LocalStack → AWS Production

Этот документ описывает пошаговый процесс переноса инфраструктуры из локального окружения (LocalStack) в реальный AWS аккаунт.

## ⚠️ Важные предупреждения

1. Никогда не коммитьте реальные секреты (пароли, ключи API) в репозиторий.
2. Убедитесь, что у вас есть права `AdministratorAccess` или эквивалентные права в целевом AWS аккаунте.
3. Миграция state-файла требует особой осторожности, чтобы не потерять состояние инфраструктуры.

## Шаг 1: Подготовка AWS окружения

1. **Создайте S3 бакет для Terraform State**:

   ```bash
   aws s3api create-bucket --bucket nestjs-microservices-tf-state-prod-123456789012 --region us-east-1
   aws s3api put-bucket-versioning --bucket nestjs-microservices-tf-state-prod-123456789012 --versioning-configuration Status=Enabled
   ```
