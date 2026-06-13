#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Port-forward к Grafana
# ОПИСАНИЕ: Предоставление локального доступа к UI Grafana
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

NAMESPACE="monitoring"
POD_NAME=$(kubectl get pods --namespace "${NAMESPACE}" -l "app.kubernetes.io/name=grafana" -o jsonpath="{.items[0].metadata.name}")

echo "🔌 Подключение к Grafana (http://localhost:8080)..."
echo "Логин: admin"
echo "Пароль: prom-operator (или из секрета, если настроен External Secrets)"

kubectl port-forward "${POD_NAME}" 8080:80 --namespace "${NAMESPACE}"
