#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Setup Local Environment
# ОПИСАНИЕ: Единая команда для поднятия всего локального стека
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

echo "🚀 Запуск настройки локального окружения..."

# 1. Запуск LocalStack
echo "📦 Запуск LocalStack..."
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
