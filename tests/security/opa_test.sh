#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: opa_test.sh
# ОПИСАНИЕ: Тестирование OPA/Gatekeeper Rego-политик
# ВЕРСИЯ: 1.0.0
# ЗАПУСК: ./tests/security/opa_test.sh
# ============================================================================

set -euo pipefail

echo "🧪 OPA: тестирование Rego-политик..."

POLICY_DIR="security/policies"
TEST_DIR="tests/security"
OPA_BIN="${OPA_BIN:-opa}"
FAILED=0

# Проверка наличия opa
if ! command -v "$OPA_BIN" &>/dev/null; then
  echo "❌ opa не найден. Установите: brew install opa"
  exit 1
fi

for policy in "$POLICY_DIR"/*.rego; do
  policy_name=$(basename "$policy")
  echo "  → Тестирование: $policy_name"

  # Ищем соответствующий test-файл
  test_file="${TEST_DIR}/$(basename "$policy" .rego)_test.rego"

  if [ -f "$test_file" ]; then
    if "$OPA_BIN" test "$policy" "$test_file" --verbose; then
      echo "    ✅ Тесты пройдены"
    else
      echo "    ❌ Ошибка в тестах"
      FAILED=1
    fi
  else
    echo "    ⚠️  Тестовый файл не найден: $test_file"
  fi
done

echo ""
if [ $FAILED -eq 0 ]; then
  echo "✅ Все OPA-тесты пройдены"
else
  echo "❌ Некоторые OPA-тесты не пройдены"
  exit 1
fi
