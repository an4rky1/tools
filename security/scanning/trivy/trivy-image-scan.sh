#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Trivy Image Scan
# ОПИСАНИЕ: Сканирование Docker-образов на наличие уязвимостей (CVE)
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Fail-fast при обнаружении уязвимостей HIGH и CRITICAL
# ============================================================================

set -euo pipefail

IMAGE_NAME="${1:-nestjs-service:latest}"
TRIVY_CACHE_DIR="${TRIVY_CACHE_DIR:-/tmp/trivy-cache}"

echo "🔍 Запуск сканирования образа: ${IMAGE_NAME}"

# Создаем директорию кэша для ускорения последующих запусков
mkdir -p "${TRIVY_CACHE_DIR}"

# Запуск Trivy с строгими параметрами
trivy image \
  --cache-dir "${TRIVY_CACHE_DIR}" \
  --severity HIGH,CRITICAL \
  --exit-code 1 \
  --format table \
  --ignore-unfixed \
  "${IMAGE_NAME}"

SCAN_EXIT_CODE=$?

if [ ${SCAN_EXIT_CODE} -eq 0 ]; then
  echo "✅ Образ ${IMAGE_NAME} прошел проверку безопасности (HIGH/CRITICAL уязвимости не найдены)."
else
  echo "❌ Образ ${IMAGE_NAME} содержит уязвимости уровня HIGH или CRITICAL. Сборка остановлена."
  exit 1
fi
