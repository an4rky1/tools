#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Minikube Start
# ОПИСАНИЕ: Инициализация и запуск локального кластера Minikube для разработки
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Выделение достаточных ресурсов для эмуляции EKS и включение нужных аддонов
# ============================================================================

set -euo pipefail

PROFILE_NAME="nestjs-local"
CPUS=4
MEMORY=8192     # 8 GB
DISK_SIZE=40000 # 40 GB

echo "🚀 Запуск Minikube с профилем: ${PROFILE_NAME}"

# Проверка наличия minikube
if ! command -v minikube &>/dev/null; then
  echo "❌ Minikube не найден. Пожалуйста, установите его: https://minikube.sigs.k8s.io/docs/start/"
  exit 1
fi

# Проверка, запущен ли уже кластер
if minikube status -p "${PROFILE_NAME}" | grep -q "Running"; then
  echo "✅ Кластер Minikube '${PROFILE_NAME}' уже запущен."
else
  echo "⚙️ Создание/запуск кластера (это может занять несколько минут)..."
  minikube start \
    --profile="${PROFILE_NAME}" \
    --driver=docker \
    --cpus="${CPUS}" \
    --memory="${MEMORY}" \
    --disk-size="${DISK_SIZE}" \
    --kubernetes-version="v1.28.0" \
    --addons=ingress,metrics-server,registry,storage-provisioner

  echo "✅ Кластер Minikube успешно запущен."
fi

# Настройка контекста kubectl
echo "🔗 Переключение контекста kubectl на ${PROFILE_NAME}..."
kubectl config use-context "${PROFILE_NAME}"

# Вывод инструкций для подключения к registry (опционально, для push локальных образов)
echo "💡 Для использования локального registry Minikube выполните:"
echo "   eval \$(minikube -p ${PROFILE_NAME} docker-env)"
echo "   docker build -t localhost:5000/my-app:latest ."
echo "   docker push localhost:5000/my-app:latest"

echo "🎉 Готово! Кластер доступен."
