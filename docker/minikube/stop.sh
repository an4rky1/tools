#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Minikube Stop
# ОПИСАНИЕ: Корректная остановка или удаление локального кластера Minikube
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Предотвращение утечек ресурсов на хост-машине разработчика
# ============================================================================

set -euo pipefail

PROFILE_NAME="nestjs-local"
ACTION="${1:-stop}" # По умолчанию 'stop', можно передать 'delete'

echo "🛑 Управление кластером Minikube '${PROFILE_NAME}' (действие: ${ACTION})"

if ! command -v minikube &>/dev/null; then
  echo "❌ Minikube не найден."
  exit 1
fi

if [ "${ACTION}" == "delete" ]; then
  echo "⚠️ ВНИМАНИЕ: Это действие удалит кластер и все данные в нем безвозвратно."
  read -p "Вы уверены? (y/n): " -n 1 -r
  echo
  if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ Операция отменена."
    exit 0
  fi

  echo "🗑️ Удаление кластера..."
  minikube delete --profile="${PROFILE_NAME}"
  echo "✅ Кластер удален."
else
  echo "⏸️ Остановка кластера..."
  minikube stop --profile="${PROFILE_NAME}"
  echo "✅ Кластер остановлен. Для запуска используйте 'make minikube-start'."
fi
