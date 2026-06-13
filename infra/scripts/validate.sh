#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Валидация всей конфигурации Terraform
# ОПИСАНИЕ: Проверяет синтаксис и форматирование всех модулей и окружений
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

echo "🛡️ Запуск валидации Terraform конфигурации..."

# 1. Проверка форматирования
echo "📝 Проверка форматирования (terraform fmt)..."
terraform fmt -recursive -check -diff
if [ $? -eq 0 ]; then
  echo "✅ Форматирование корректно."
else
  echo "❌ Ошибки форматирования. Выполните 'terraform fmt -recursive'"
  exit 1
fi

# 2. Валидация модулей
echo "📦 Валидация модулей..."
for module_dir in ../modules/*/; do
  echo "  -> Проверка модуля: $(basename "$module_dir")"
  (cd "$module_dir" && terraform init -backend=false -input=false >/dev/null && terraform validate)
done

# 3. Валидация окружений
echo "🌍 Валидация окружений..."
for env_dir in ../environments/*/; do
  echo "  -> Проверка окружения: $(basename "$env_dir")"
  (cd "$env_dir" && terraform init -backend=false -input=false >/dev/null && terraform validate)
done

echo "🎉 Все проверки успешно пройдены!"
