#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Setup Local Environment
# ОПИСАНИЕ: Единая команда для поднятия всего локального стека
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

echo "🚀 Запуск настройки локального окружения..."

# 1. Запуск MiniStack
echo "📦 Запуск MiniStack..."
make -C docker ministack-up
echo "⏳ Ожидание готовности MiniStack API..."
timeout 60 bash -c 'until curl -s -o /dev/null -w "%{http_code}" http://localhost:4566/_ministack/health | grep -q "200"; do sleep 2; done'
if [ $? -eq 0 ]; then
  echo "✅ MiniStack успешно запущен и готов к работе."
else
  echo "❌ MiniStack не ответил в течение 60 секунд. Проверьте логи docker."
  exit 1
fi

# 2. Запуск микросервисов
echo "🚀 Запуск микросервисов..."
make -C docker up

# 2. Запуск Minikube
echo "☸️ Запуск Minikube..."
make -C docker minikube-start

# 3. Деплой базовых манифестов
echo "📡 Деплой базовых манифестов в Minikube..."
make -C k8s namespaces
make -C k8s rbac

# 4. Установка инфраструктурного umbrella chart
echo "🏗️ Установка infrastructure umbrella chart..."
make -C k8s infra-local

echo "✅ Локальное окружение успешно настроено!"
echo "💡 Проверьте статус: kubectl get pods -A"
