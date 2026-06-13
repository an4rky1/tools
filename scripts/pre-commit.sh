#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Pre-commit Hook Wrapper
# ОПИСАНИЕ: Локальная обертка для запуска pre-commit перед push
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

echo "🪝 Запуск pre-commit проверок..."

if ! command -v pre-commit &>/dev/null; then
  echo "❌ pre-commit не установлен. Выполните: pip install pre-commit"
  exit 1
fi

# Запуск pre-commit для всех файлов
pre-commit run --all-files

echo "✅ Pre-commit проверки пройдены."
