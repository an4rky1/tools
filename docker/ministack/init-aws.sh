#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: MiniStack Initialization
# ОПИСАНИЕ: Создание базовых ресурсов AWS при старте MiniStack
# ВЕРСИЯ: 2.0.0
# ПРИНЦИП: Использование aws-cli с endpoint на localhost:4566
# ============================================================================

set -euo pipefail

echo "Начало инициализации ресурсов MiniStack..."

AWS_CMD="aws --endpoint-url=http://localhost:4566 --region us-east-1"

REGION="us-east-1"
PROJECT="nestjs-microservices"

# ----------------------------------------------------------------------------
# 1. S3 BUCKETS
# ----------------------------------------------------------------------------
echo "Создание S3 бакетов..."
$AWS_CMD s3api create-bucket --bucket "${PROJECT}-artifacts-local" --region $REGION

# ----------------------------------------------------------------------------
# 2. SECRETS MANAGER
# ----------------------------------------------------------------------------
echo "Создание секретов в Secrets Manager..."
$AWS_CMD secretsmanager create-secret \
  --name "${PROJECT}/local/database" \
  --secret-string '{"username":"nestjs_admin","password":"LocalDevPassword123!"}'

echo "Инициализация MiniStack успешно завершена!"
