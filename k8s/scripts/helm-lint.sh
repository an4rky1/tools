#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Линтинг всех Helm чартов
# ОПИСАНИЕ: Проверка синтаксиса и валидности values для каждого чарта
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

echo "🛡️ Запуск helm lint для всех чартов..."

ERRORS=0

# Функция для линтинга одного чарта
lint_chart() {
  local chart_path=$1
  local values_file=${2:-""}
  echo "  -> Линтинг: $(basename "$chart_path") ${values_file:+с $values_file}"
  if [ -n "$values_file" ]; then
    helm lint "$chart_path" -f "$values_file" || {
      ERRORS=$((ERRORS + 1))
      echo "❌ Ошибка в $chart_path"
    }
  else
    helm lint "$chart_path" || {
      ERRORS=$((ERRORS + 1))
      echo "❌ Ошибка в $chart_path"
    }
  fi
}

# 1. Линтинг базового чарта
lint_chart "charts/base-service" "charts/base-service/values.yaml"
lint_chart "charts/base-service" "charts/base-service/values-local.yaml"
lint_chart "charts/base-service" "charts/base-service/values-production.yaml"

# 2. Линтинг umbrella infrastructure чарта
if [ -f "charts/infrastructure/values.yaml" ]; then
  lint_chart "charts/infrastructure" "charts/infrastructure/values.yaml"
  lint_chart "charts/infrastructure" "charts/infrastructure/values-local.yaml"
fi

# 3. Линтинг чарта ArgoCD App of Apps
lint_chart "charts/argocd-apps" "charts/argocd-apps/values.yaml"

if [ $ERRORS -eq 0 ]; then
  echo "✅ Все Helm чарты прошли lint проверку успешно!"
else
  echo "❌ Найдено ошибок: $ERRORS. Исправьте указанные проблемы перед деплоем."
  exit 1
fi
