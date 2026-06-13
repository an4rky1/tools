#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Ротация секретов
# ОПИСАНИЕ: Принудительная синхронизация External Secrets для обновления данных из AWS SM
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

NAMESPACE="${1:-nestjs-production}"

echo "🔄 Запуск ротации секретов в неймспейсе: ${NAMESPACE}"

# Находим все ExternalSecrets в указанном неймспейсе
EXTERNAL_SECRETS=$(kubectl get externalsecrets.external-secrets.io -n "${NAMESPACE}" -o jsonpath='{.items[*].metadata.name}')

if [ -z "$EXTERNAL_SECRETS" ]; then
  echo "⚠️ ExternalSecrets не найдены в неймспейсе ${NAMESPACE}."
  exit 0
fi

for es in $EXTERNAL_SECRETS; do
  echo "  -> Обновление ExternalSecret: ${es}"
  # Аннотирование заставляет External Secrets Operator немедленно синхронизировать секрет
  kubectl annotate externalsecret "${es}" -n "${NAMESPACE}" force-sync="$(date +%s)" --overwrite
done

echo "✅ Команда на синхронизацию секретов отправлена. Проверьте статус через: kubectl get externalsecrets -n ${NAMESPACE}"
