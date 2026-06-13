#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Build All Docker Images
# ОПИСАНИЕ: Сборка всех микросервисов из корня репозитория
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Использование buildx для кеширования и параллельной сборки
# ============================================================================

set -euo pipefail

IMAGE_TAG="${1:-local-dev}"
DOCKERFILE_PATH="docker/services/nestjs-base/Dockerfile"

echo "🔨 Начало сборки Docker образов с тегом: ${IMAGE_TAG}"

# Список сервисов для сборки (можно расширять)
SERVICES=("api-gateway" "user-service" "order-service")

for SERVICE in "${SERVICES[@]}"; do
  echo "📦 Сборка сервиса: ${SERVICE}"
  docker build \
    --file "${DOCKERFILE_PATH}" \
    --tag "nestjs-${SERVICE}:${IMAGE_TAG}" \
    --build-arg SERVICE_NAME="${SERVICE}" \
    .
done

echo "✅ Сборка всех образов успешно завершена."
echo "💡 Проверьте образы: docker images | grep nestjs"
