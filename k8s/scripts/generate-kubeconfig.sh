#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Генерация kubeconfig для EKS кластера
# ОПИСАНИЕ: Автоматическое обновление конфига kubectl для работы с production
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

CLUSTER_NAME="${CLUSTER_NAME:-nestjs-prod-eks}"
REGION="${AWS_REGION:-us-east-1}"
OUTPUT_PATH="${KUBECONFIG:-~/.kube/config}"

echo "🔑 Генерация kubeconfig для кластера: ${CLUSTER_NAME}..."

# Проверка наличия AWS CLI
if ! command -v aws &>/dev/null; then
  echo "❌ AWS CLI не найден. Установите его перед запуском скрипта."
  exit 1
fi

# Обновление kubeconfig через aws eks update-kubeconfig
aws eks update-kubeconfig \
  --name "$CLUSTER_NAME" \
  --region "$REGION" \
  --kubeconfig "$OUTPUT_PATH" \
  --alias "production"

echo "✅ Kubeconfig успешно обновлен: $OUTPUT_PATH"
echo "💡 Проверьте подключение: kubectl --context production cluster-info"
