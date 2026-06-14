#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Bootstrap Terraform State Backend
# ОПИСАНИЕ: Создание S3 bucket + DynamoDB для хранения state файлов
# ВЕРСИЯ: 1.0.0
# ВЫПОЛНЯТЬ: Перед terraform init в production окружении
# ТРЕБУЕТ: AWS CLI, права на создание S3 и DynamoDB
# ============================================================================

set -euo pipefail

PROJECT_NAME="${1:-nestjs-microservices}"
AWS_REGION="${2:-us-east-1}"
AWS_ACCOUNT_ID="${3:-123456789012}"

BUCKET_NAME="${PROJECT_NAME}-tf-state-${AWS_ACCOUNT_ID}"
TABLE_NAME="${PROJECT_NAME}-tf-locks"

echo "🚀 Bootstrap Terraform state backend"
echo "========================================"
echo "Project:    ${PROJECT_NAME}"
echo "Region:     ${AWS_REGION}"
echo "Account:    ${AWS_ACCOUNT_ID}"
echo "Bucket:     ${BUCKET_NAME}"
echo "DynamoDB:   ${TABLE_NAME}"
echo ""

# ----------------------------------------------------------------------------
# 1. S3 BUCKET
# ----------------------------------------------------------------------------
echo "📦 Создание S3 bucket: ${BUCKET_NAME}"

if aws s3api head-bucket --bucket "${BUCKET_NAME}" 2>/dev/null; then
  echo "   ✅ Bucket уже существует"
else
  aws s3api create-bucket \
    --bucket "${BUCKET_NAME}" \
    --region "${AWS_REGION}" \
    --create-bucket-configuration LocationConstraint="${AWS_REGION}"

  aws s3api put-bucket-versioning \
    --bucket "${BUCKET_NAME}" \
    --versioning-configuration Status=Enabled

  aws s3api put-public-access-block \
    --bucket "${BUCKET_NAME}" \
    --public-access-block-configuration \
      BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

  aws s3api put-bucket-encryption \
    --bucket "${BUCKET_NAME}" \
    --server-side-encryption-configuration \
      '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

  echo "   ✅ Bucket создан"
fi

# ----------------------------------------------------------------------------
# 2. DYNAMODB TABLE
# ----------------------------------------------------------------------------
echo "🔒 Создание DynamoDB table: ${TABLE_NAME}"

if aws dynamodb describe-table --table-name "${TABLE_NAME}" 2>/dev/null; then
  echo "   ✅ Таблица уже существует"
else
  aws dynamodb create-table \
    --table-name "${TABLE_NAME}" \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --region "${AWS_REGION}"

  echo "   ✅ Таблица создана"
fi

echo ""
echo "✅ Bootstrap завершен!"
echo ""
echo "Далее:"
echo "  1. Отредактируйте infra/environments/production/backend.tf"
echo "     (укажите актуальные bucket и region)"
echo "  2. Выполните: cd infra/environments/production && terraform init"
