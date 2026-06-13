#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Setup AWS Environment
# ОПИСАНИЕ: Подготовка AWS аккаунта к развертыванию Terraform (S3 + DynamoDB)
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

AWS_REGION="${AWS_REGION:-us-east-1}"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
BUCKET_NAME="nestjs-microservices-tf-state-prod-${ACCOUNT_ID}"
TABLE_NAME="nestjs-microservices-tf-locks"

echo "🚀 Подготовка AWS окружения для аккаунта: ${ACCOUNT_ID}"

# Проверка аутентификации AWS
if ! aws sts get-caller-identity &>/dev/null; then
  echo "❌ Ошибка: Не удалось получить данные AWS Identity. Выполните 'aws sso login' или настройте креденшалы."
  exit 1
fi

# 1. Создание S3 бакета для state
echo "📦 Создание S3 бакета: ${BUCKET_NAME}"
if ! aws s3api head-bucket --bucket "${BUCKET_NAME}" 2>/dev/null; then
  aws s3api create-bucket --bucket "${BUCKET_NAME}" --region "${AWS_REGION}"
  aws s3api put-bucket-versioning --bucket "${BUCKET_NAME}" --versioning-configuration Status=Enabled
  aws s3api put-public-access-block --bucket "${BUCKET_NAME}" --public-access-block-configuration "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"
  echo "✅ S3 бакет создан и защищен."
else
  echo "ℹ️ S3 бакет уже существует."
fi

# 2. Создание DynamoDB таблицы для локов
echo "🗄️ Создание DynamoDB таблицы: ${TABLE_NAME}"
if ! aws dynamodb describe-table --table-name "${TABLE_NAME}" &>/dev/null; then
  aws dynamodb create-table \
    --table-name "${TABLE_NAME}" \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --region "${AWS_REGION}"
  echo "✅ DynamoDB таблица создана."
else
  echo "ℹ️ DynamoDB таблица уже существует."
fi

echo "✅ AWS окружение успешно подготовлено для Terraform!"
