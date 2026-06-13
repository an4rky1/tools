# ============================================================================
# СКРИПТ: Аудит RBAC
# ОПИСАНИЕ: Поиск подозрительных или избыточных прав в кластере Kubernetes
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

echo "🔍 Запуск аудита RBAC..."

echo "1. Поиск ClusterRoleBinding, предоставляющих права cluster-admin:"
kubectl get clusterrolebindings -o json | jq -r '.items[] | select(.roleRef.name == "cluster-admin") | .metadata.name'

echo "2. Поиск RoleBinding, предоставляющих права на изменение секретов:"
kubectl get rolebindings --all-namespaces -o json | jq -r '.items[] | select(.rules[]?.resources[]? == "secrets" and (.rules[]?.verbs[]? == "create" or .rules[]?.verbs[]? == "update")) | "Namespace: \(.metadata.namespace), Name: \(.metadata.name)"'

echo "3. Поиск ServiceAccounts с automountServiceAccountToken: true (вне kube-system):"
kubectl get serviceaccounts --all-namespaces -o json | jq -r '.items[] | select(.automountServiceAccountToken == true and .metadata.namespace != "kube-system") | "Namespace: \(.metadata.namespace), SA: \(.metadata.name)"'

echo "✅ Аудит RBAC завершен."
