#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Инициализация MiniStack окружения
# ОПИСАНИЕ: Запускает MiniStack и подготавливает его к работе с Terraform
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

echo "🚀 Запуск MiniStack..."
# Запускаем MiniStack в фоновом режиме через docker-compose (предполагается наличие docker-compose.yml в корне или infra/)
# Если используется глобальный docker-compose, путь нужно адаптировать
docker compose -f ../../docker/ministack/docker-compose.yml up -d

echo "⏳ Ожидание готовности MiniStack API..."
# Проверяем доступность эндпоинта MiniStack с таймаутом 60 секунд
timeout 60 bash -c 'until curl -s http://localhost:4566/_ministack/health | grep -q "\"running\""; do sleep 2; done'

if [ $? -eq 0 ]; then
  echo "✅ MiniStack успешно запущен и готов к работе."
else
  echo "❌ MiniStack не ответил в течение 60 секунд. Проверьте логи docker."
  exit 1
fi

echo "📦 Инициализация Terraform..."
terraform init -reconfigure

echo "✨ Готово! Теперь можно выполнять 'make plan' или 'make apply'."
