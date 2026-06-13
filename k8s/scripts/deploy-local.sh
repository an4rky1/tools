#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Деплой в локальное окружение (Minikube / Kind)
# ОПИСАНИЕ: Применяет манифесты и чарты для локальной разработки
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

echo "🚀 Начало деплоя в локальное окружение..."

# 1. Применяем базовые манифесты (Namespaces, RBAC)
echo "📦 Применение базовых манифестов (Namespaces, RBAC)..."
kubectl apply -f manifests/namespaces/
kubectl apply -f manifests/rbac/

# 2. Устанавливаем инфраструктурные чарты через Helm
echo "🔧 Установка infra-services..."
helm install infra-argocd charts/infra-services/argocd -f charts/infra-services/argocd/values.yaml --namespace argocd --create-namespace
helm install infra-cert-manager charts/infra-services/cert-manager -f charts/infra-services/cert-manager/values.yaml --namespace cert-manager --create-namespace
helm install infra-external-dns charts/infra-services/external-dns -f charts/infra-services/external-dns/values.yaml --namespace external-dns --create-namespace

# 3. Деплой тестового микросервиса через App of Apps (или напрямую)
echo "📡 Деплой приложения через ArgoCD App of Apps..."
helm install root-app charts/argocd-apps -f charts/argocd-apps/values-local.yaml --namespace argocd

echo "✅ Локальный деплой успешно завершен!"
echo "💡 Проверьте статус подов: kubectl get pods -A"
