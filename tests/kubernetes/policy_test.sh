#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: policy_test.sh
# ОПИСАНИЕ: Conftest — пакетная валидация Helm-шаблонов и манифестов
# ВЕРСИЯ: 1.0.0
# ЗАПУСК: ./tests/kubernetes/policy_test.sh
# ============================================================================

set -euo pipefail

echo "🧪 Conftest: валидация Helm-чартов..."

CHARTS_DIR="k8s/charts"
POLICY_DIR="tests/kubernetes"
FAILED=0

for chart in "$CHARTS_DIR"/*/; do
  chart_name=$(basename "$chart")
  echo "  → Проверка чарта: $chart_name"

  # Проверяем все values-файлы
  for values_file in "$chart"values*.yaml; do
    if [ -f "$values_file" ]; then
      echo "    Values: $(basename "$values_file")"

      # Генерируем манифесты и прогоняем через conftest
      if ! helm template "$chart_name" "$chart" \
        --values "$values_file" \
        2>/dev/null | conftest test --policy "$POLICY_DIR" -; then
        echo "    ❌ Нарушение политик в $chart_name/$(basename "$values_file")"
        FAILED=1
      else
        echo "    ✅ Политики пройдены"
      fi
    fi
  done
done

echo ""
if [ $FAILED -eq 0 ]; then
  echo "✅ Все политики пройдены успешно"
else
  echo "❌ Некоторые проверки не пройдены"
  exit 1
fi
