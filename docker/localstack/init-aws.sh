#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: LocalStack Initialization
# ОПИСАНИЕ: Создание базовых ресурсов AWS при первом запуске LocalStack
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Использование awslocal CLI для создания ресурсов, необходимых приложению
# ============================================================================

set -euo pipefail

echo "🚀 Начало инициализации ресурсов LocalStack..."

# Используем awslocal (обертка над aws-cli, автоматически направляющая запросы на localhost:4566)
# Если awslocal недоступен, используем aws с явным указанием endpoint
AWS_CMD="awslocal"
if ! command -v awslocal &>/dev/null; then
  AWS_CMD="aws --endpoint-url=http://localhost:4566"
fi

REGION="us-east-1"
PROJECT="nestjs-microservices"

# ----------------------------------------------------------------------------
# 1. S3 BUCKETS
# ----------------------------------------------------------------------------
echo "📦 Создание S3 бакетов..."
$AWS_CMD s3api create-bucket --bucket "${PROJECT}-tf-state-local" --region $REGION
$AWS_CMD s3api create-bucket --bucket "${PROJECT}-artifacts-local" --region $REGION

# ----------------------------------------------------------------------------
# 2. SECRETS MANAGER
# ----------------------------------------------------------------------------
echo "🔐 Создание секретов в Secrets Manager..."
$AWS_CMD secretsmanager create-secret \
  --name "${PROJECT}/local/database" \
  --secret-string '{"username":"nestjs_admin","password":"LocalDevPassword123!"}'

$AWS_CMD secretsmanager create-secret \
  --name "${PROJECT}/local/redis" \
  --secret-string '{"password":""}'

# ----------------------------------------------------------------------------
# 3. KMS KEYS
# ----------------------------------------------------------------------------
echo "🔑 Создание KMS ключей..."
$AWS_CMD kms create-key \
  --description "Local KMS key for EKS secrets emulation" \
  --tags TagKey=Name,TagValue="${PROJECT}-eks-secrets-key-local"

# ----------------------------------------------------------------------------
# 4. DYNAMODB (Для Terraform State Locking в local env)
# ----------------------------------------------------------------------------
echo "🗄️ Создание DynamoDB таблицы для локов Terraform..."
$AWS_CMD dynamodb create-table \
  --table-name "${PROJECT}-tf-locks-local" \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5

echo "✅ Инициализация LocalStack успешно завершена!"
echo "💡 Проверьте состояние сервисов: curl http://localhost:4566/_localstack/health"
