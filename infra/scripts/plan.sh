#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Обертка для Terraform Plan
# ОПИСАНИЕ: Выполняет безопасный план изменений с выводом в консоль
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

ENVIRONMENT=${1:-local}
echo "🔍 Выполнение terraform plan для окружения: ${ENVIRONMENT}"

# Переходим в директорию окружения
cd "$(dirname "$0")/../environments/${ENVIRONMENT}"

# Выполняем plan с детальным выводом
terraform plan -out=tfplan -input=false

echo "✅ План успешно сгенерирован. Файл: tfplan"
echo "💡 Для применения изменений выполните: terraform apply tfplan"
