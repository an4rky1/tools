#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Инициализация LocalStack окружения
# ОПИСАНИЕ: Запускает LocalStack и подготавливает его к работе с Terraform
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

echo "🚀 Запуск LocalStack..."
# Запускаем LocalStack в фоновом режиме через docker-compose (предполагается наличие docker-compose.yml в корне или infra/)
# Если используется глобальный docker-compose, путь нужно адаптировать
docker compose -f ../../docker/localstack/docker-compose.yml up -d

echo "⏳ Ожидание готовности LocalStack API..."
# Проверяем доступность эндпоинта LocalStack с таймаутом 60 секунд
timeout 60 bash -c 'until curl -s http://localhost:4566/_localstack/health | grep -q "\"running\""; do sleep 2; done'

if [ $? -eq 0 ]; then
  echo "✅ LocalStack успешно запущен и готов к работе."
else
  echo "❌ LocalStack не ответил в течение 60 секунд. Проверьте логи docker."
  exit 1
fi

echo "📦 Инициализация Terraform..."
terraform init -reconfigure

echo "✨ Готово! Теперь можно выполнять 'make plan' или 'make apply'."
