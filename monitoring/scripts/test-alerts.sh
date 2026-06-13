#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Тестирование алертов
# ОПИСАНИЕ: Генерация тестовых данных для проверки срабатывания Alertmanager
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

echo "⚠️ ВНИМАНИЕ: Этот скрипт создаст тестовую нагрузку для проверки алертов."
read -p "Продолжить? (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
  echo "❌ Отменено."
  exit 1
fi

NAMESPACE="nestjs-local" # Заменить на целевой namespace для теста

echo "📡 Создание тестовой нагрузки (высокий CPU) на 2 минуты..."
kubectl run load-test --image=busybox --namespace="${NAMESPACE}" --restart=Never -- /bin/sh -c "while true; do :; done"

echo "⏳ Ожидание срабатывания алерта KubernetesHighCPUUsage (обычно 1-2 минуты)..."
sleep 120

echo "🧹 Очистка тестового пода..."
kubectl delete pod load-test --namespace="${NAMESPACE}" --ignore-not-found=true

echo "✅ Тест завершен. Проверьте канал Slack или UI Alertmanager на наличие уведомлений."
