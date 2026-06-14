#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: ministack_test.sh
# ОПИСАНИЕ: Интеграционные тесты локального окружения (MiniStack + TF)
# ВЕРСИЯ: 1.0.0
# ЗАПУСК: ./tests/integration/ministack_test.sh
# ============================================================================

set -euo pipefail

echo "🧪 Интеграционные тесты MiniStack..."
FAILED=0

# Проверяем, что MiniStack запущен
if ! curl -s http://localhost:4566/_ministack/health | jq -e '.services.s3 == "available"' > /dev/null 2>&1; then
  echo "❌ MiniStack S3 недоступен"
  FAILED=1
else
  echo "✅ MiniStack S3: available"
fi

if ! curl -s http://localhost:4566/_ministack/health | jq -e '.services.dynamodb == "available"' > /dev/null 2>&1; then
  echo "❌ MiniStack DynamoDB недоступен"
  FAILED=1
else
  echo "✅ MiniStack DynamoDB: available"
fi

if ! curl -s http://localhost:4566/_ministack/health | jq -e '.services.secretsmanager == "available"' > /dev/null 2>&1; then
  echo "❌ MiniStack Secrets Manager недоступен"
  FAILED=1
else
  echo "✅ MiniStack Secrets Manager: available"
fi

# Проверяем Terraform plan
echo ""
echo "🧪 Валидация Terraform (local environment)..."
if terraform -chdir=infra/environments/local init -backend=false && \
   terraform -chdir=infra/environments/local validate; then
  echo "✅ Terraform валидация пройдена"
else
  echo "❌ Terraform валидация не пройдена"
  FAILED=1
fi

echo ""
if [ $FAILED -eq 0 ]; then
  echo "✅ Все интеграционные тесты пройдены"
else
  echo "❌ Некоторые интеграционные тесты не пройдены"
  exit 1
fi
