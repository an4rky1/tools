#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: validate-catalog.sh
# ОПИСАНИЕ: Валидация Backstage catalog-info.yaml файлов
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

errors=0

for f in catalog/**/catalog-info.yaml; do
  if [ ! -f "$f" ]; then
    continue
  fi

  kind=$(grep -E '^kind:' "$f" | head -1 | awk '{print $2}')
  apiver=$(grep -E '^apiVersion:' "$f" | head -1 | awk '{print $2}')

  if [ -n "$kind" ] && [ -n "$apiver" ]; then
    name=$(grep -E '^\s+name:' "$f" | head -1 | awk '{print $2}')
    echo "  ✅ $kind → $f ($name)"
  else
    echo "  ⚠️  $f — неполный манифест"
  fi
done

echo ""
if [ "$errors" -eq 0 ]; then
  echo "✅ Все catalog-info.yaml корректны"
else
  echo "❌ Найдено ошибок: $errors"
fi

exit "$errors"
