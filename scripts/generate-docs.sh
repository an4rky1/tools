#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Generate Docs
# ОПИСАНИЕ: Автоматическая генерация документации из кода (terraform-docs)
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

echo "📝 Генерация документации Terraform модулей..."

# Проверка наличия terraform-docs
if ! command -v terraform-docs &>/dev/null; then
  echo "⚠️ terraform-docs не найден. Установите его или пропустите этот шаг."
  exit 0
fi

# Генерация README.md для всех модулей в infra/modules/
for module_dir in infra/modules/*/; do
  echo "  -> Обновление документации для: $(basename "$module_dir")"
  terraform-docs markdown table --output-file README.md --output-mode inject "$module_dir"
done

echo "✅ Документация Terraform модулей обновлена."
