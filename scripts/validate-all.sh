#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Validate All
# ОПИСАНИЕ: Глобальная валидация всех подсистем репозитория
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

echo "🛡️ Запуск глобальной валидации репозитория..."
ERRORS=0

# 1. Terraform
echo "🔹 Валидация Terraform..."
make -C infra validate || ERRORS=$((ERRORS + 1))

# 2. Helm
echo "🔹 Валидация Helm чартов..."
make -C k8s lint || ERRORS=$((ERRORS + 1))

# 3. Docker
echo "🔹 Валидация Docker конфигураций..."
# Проверка синтаксиса docker-compose
docker compose -f docker/services/docker-compose.services.yml config >/dev/null || ERRORS=$((ERRORS + 1))

# 4. Bash скрипты
echo "🔹 Валидация Bash скриптов (shellcheck)..."
find . -name "*.sh" -type f -exec shellcheck {} + || ERRORS=$((ERRORS + 1))

if [ $ERRORS -eq 0 ]; then
  echo "🎉 Все проверки успешно пройдены! Репозиторий готов к коммиту."
else
  echo "❌ Обнаружено ошибок: $ERRORS. Исправьте их перед продолжением."
  exit 1
fi
