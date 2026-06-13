#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Push to Amazon ECR
# ОПИСАНИЕ: Аутентификация и отправка образов в реестр контейнеров AWS
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Использование AWS CLI v2 для получения токена аутентификации
# ============================================================================

set -euo pipefail

AWS_REGION="${AWS_REGION:-us-east-1}"
AWS_ACCOUNT_ID="${AWS_ACCOUNT_ID:-123456789012}"
IMAGE_TAG="${1:-latest}"
REPO_NAME="nestjs-service"

ECR_URI="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${REPO_NAME}"
FULL_IMAGE_TAG="${ECR_URI}:${IMAGE_TAG}"

echo "🚀 Подготовка к отправке образа в ECR: ${FULL_IMAGE_TAG}"

# 1. Аутентификация Docker в ECR
echo "🔑 Аутентификация в ECR..."
aws ecr get-login-password --region "${AWS_REGION}" | docker login --username AWS --password-stdin "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"

# 2. Тегирование локального образа
echo "🏷️ Тегирование образа..."
docker tag "nestjs-service:${IMAGE_TAG}" "${FULL_IMAGE_TAG}"

# 3. Отправка образа в реестр
echo "📤 Отправка образа в ECR..."
docker push "${FULL_IMAGE_TAG}"

echo "✅ Образ успешно отправлен в ECR."
