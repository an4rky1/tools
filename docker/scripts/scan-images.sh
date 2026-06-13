#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Scan Docker Images
# ОПИСАНИЕ: Проверка локальных образов на наличие CVE с помощью Trivy
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Блокировка при обнаружении HIGH/CRITICAL уязвимостей
# ============================================================================

set -euo pipefail

IMAGE_NAME="${1:-nestjs-service:local-dev}"

echo "🔍 Запуск сканирования безопасности образа: ${IMAGE_NAME}"

# Проверка наличия Trivy
if ! command -v trivy &>/dev/null; then
  echo "❌ Trivy не найден. Установите его: https://aquasecurity.github.io/trivy/"
  exit 1
fi

# Запуск сканирования
trivy image \
  --severity HIGH,CRITICAL \
  --exit-code 1 \
  --ignore-unfixed \
  "${IMAGE_NAME}"

SCAN_EXIT_CODE=$?

if [ ${SCAN_EXIT_CODE} -eq 0 ]; then
  echo "✅ Образ ${IMAGE_NAME} прошел проверку безопасности."
else
  echo "❌ Образ ${IMAGE_NAME} содержит критические уязвимости. Отправка в production запрещена."
  exit 1
fi
