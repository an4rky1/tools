#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Деплой в локальное окружение (Minikube / Kind)
# ОПИСАНИЕ: Установка инфраструктурного umbrella chart через upstream-зависимости
# ВЕРСИЯ: 2.0.0
# ============================================================================

set -euo pipefail

echo "🚀 Начало деплоя в локальное окружение..."

# 1. Применяем базовые манифесты (Namespaces, RBAC)
echo "📦 Применение базовых манифестов (Namespaces, RBAC)..."
kubectl apply -f manifests/namespaces/
kubectl apply -f manifests/rbac/

# 2. Подтягиваем upstream-зависимости umbrella chart
echo "🔧 Подтягивание зависимостей umbrella chart..."
helm dependency update charts/infrastructure/

# 3. Устанавливаем инфраструктурный umbrella чарт (только core для локальной разработки)
echo "🏗️ Установка infrastructure umbrella chart..."
helm upgrade --install infrastructure charts/infrastructure/ \
  --values charts/infrastructure/values-local.yaml \
  --create-namespace

# 4. Деплой тестового микросервиса через ArgoCD App of Apps
echo "📡 Деплой приложения через ArgoCD App of Apps..."
helm upgrade --install root-app charts/argocd-apps \
  -f charts/argocd-apps/values-local.yaml \
  --namespace argocd

echo "✅ Локальный деплой успешно завершен!"
echo "💡 Проверьте статус подов: kubectl get pods -A"
