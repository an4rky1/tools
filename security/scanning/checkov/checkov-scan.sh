#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Checkov Scan
# ОПИСАНИЕ: Статический анализ конфигураций IaC с помощью Checkov
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Строгий режим (без soft-fail), использование конфигурационного файла
# ============================================================================

set -euo pipefail

TARGET_DIR="${1:-.}"
CONFIG_FILE="${2:-.checkov.yaml}"

echo "🔍 Запуск Checkov сканирования в директории: ${TARGET_DIR}"

# Проверка наличия конфигурационного файла
if [ ! -f "${CONFIG_FILE}" ]; then
  echo "⚠️ Конфигурационный файл ${CONFIG_FILE} не найден. Используются настройки по умолчанию."
  checkov -d "${TARGET_DIR}" --framework terraform kubernetes dockerfile --compact
else
  checkov -c "${CONFIG_FILE}" -d "${TARGET_DIR}" --compact
fi

SCAN_EXIT_CODE=$?

if [ ${SCAN_EXIT_CODE} -eq 0 ]; then
  echo "✅ Checkov: Нарушений политик безопасности не обнаружено."
else
  echo "❌ Checkov: Обнаружены нарушения политик безопасности. См. вывод выше."
  exit 1
fi
