#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Установка стека мониторинга
# ОПИСАНИЕ: Последовательная установка Prometheus, Loki, Jaeger и OTEL Collector
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

NAMESPACE="monitoring"
echo "🚀 Начало установки стека мониторинга в namespace: ${NAMESPACE}"

# 1. Создание namespace
kubectl create namespace "${NAMESPACE}" --dry-run=client -o yaml | kubectl apply -f -

# 2. Добавление Helm репозиториев
echo "📦 Добавление Helm репозиториев..."
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo add grafana https://grafana.github.io/helm-charts
helm repo add jaegertracing https://jaegertracing.github.io/helm-charts
helm repo update

# 3. Установка Prometheus Stack
echo "⚙️ Установка Prometheus Stack..."
helm upgrade --install prometheus prometheus-community/kube-prometheus-stack \
  --namespace "${NAMESPACE}" \
  -f ../prometheus/values.yaml

# 4. Установка Loki и Promtail
echo "⚙️ Установка Loki и Promtail..."
helm upgrade --install loki grafana/loki --namespace "${NAMESPACE}" -f ../loki/values.yaml
helm upgrade --install promtail grafana/promtail --namespace "${NAMESPACE}" -f ../loki/promtail/values.yaml

# 5. Установка Jaeger
echo "⚙️ Установка Jaeger..."
helm upgrade --install jaeger jaegertracing/jaeger --namespace "${NAMESPACE}" -f ../jaeger/values.yaml

# 6. Применение конфигурации OTEL Collector
echo "⚙️ Применение OpenTelemetry Collector..."
kubectl create configmap otel-collector-config \
  --from-file=collector-config.yaml=../opentelemetry/collector/config.yaml \
  --namespace "${NAMESPACE}" \
  --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f ../opentelemetry/collector/deployment.yaml

echo "✅ Установка стека мониторинга успешно завершена!"
