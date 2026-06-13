#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Trivy IaC Scan
# ОПИСАНИЕ: Сканирование конфигураций Terraform и Kubernetes на misconfigurations
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Проверка соответствия best practices (CIS, AWS Foundational Security)
# ============================================================================

set -euo pipefail

TARGET_DIR="${1:-.}"
TRIVY_CACHE_DIR="${TRIVY_CACHE_DIR:-/tmp/trivy-cache}"

echo "🔍 Запуск сканирования IaC в директории: ${TARGET_DIR}"

mkdir -p "${TRIVY_CACHE_DIR}"

# Сканирование с выводом в формате table для CI/CD и exit-code 1 при finding-ах
trivy config \
  --cache-dir "${TRIVY_CACHE_DIR}" \
  --severity HIGH,CRITICAL \
  --exit-code 1 \
  --format table \
  --ignorefile .trivyignore \
  "${TARGET_DIR}"

SCAN_EXIT_CODE=$?

if [ ${SCAN_EXIT_CODE} -eq 0 ]; then
  echo "✅ IaC конфигурации прошли проверку безопасности."
else
  echo "❌ Обнаружены критические misconfigurations в IaC. Проверьте вывод выше."
  exit 1
fi
