#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Деплой в Production через ArgoCD
# ОПИСАНИЕ: Bootstrap ArgoCD и установка корневого приложения
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

REPO_URL="${REPO_URL:-https://github.com/nestjs-microservices/infra.git}"
TARGET_REVISION="${TARGET_REVISION:-HEAD}"

echo "🚀 Начало production деплоя через ArgoCD..."

# 1. Установка ArgoCD (если не установлен)
if ! kubectl get deployment argocd-server -n argocd &>/dev/null; then
  echo "📦 Установка ArgoCD..."
  kubectl create namespace argocd || true
  kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
  echo "⏳ Ожидание готовности ArgoCD API..."
  kubectl rollout status deployment/argocd-server -n argocd --timeout=300s
fi

# 2. Применение Namespaces и RBAC вручную (ArgoCD не управляет infra до bootstrap)
echo "🛡️ Применение Namespaces и RBAC..."
kubectl apply -f manifests/namespaces/production.yaml
kubectl apply -f manifests/namespaces/monitoring.yaml
kubectl apply -f manifests/rbac/

# 3. Bootstrap корневого приложения ArgoCD (App of Apps)
echo "🌐 Создание корневого приложения ArgoCD..."
kubectl apply -f - <<EOF
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: nestjs-root-app
  namespace: argocd
spec:
  project: default
  source:
    repoURL: ${REPO_URL}
    targetRevision: ${TARGET_REVISION}
    path: k8s/argocd-apps
    helm:
      valueFiles:
        - values-production.yaml
  destination:
    server: https://kubernetes.default.svc
    namespace: argocd
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
    syncOptions:
      - CreateNamespace=true
EOF

echo "✅ Production деплой успешно инициализирован!"
echo "🔗 Откройте ArgoCD UI: http://localhost:8080 (kubectl port-forward svc/argocd-server -n argocd 8080:443)"
