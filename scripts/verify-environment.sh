#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Verify Environment
# ОПИСАНИЕ: Проверка наличия необходимых инструментов в системе разработчика
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Fail fast, если базовые инструменты не установлены
# ============================================================================

set -euo pipefail

echo "🔧 Проверка окружения разработчика..."

declare -a TOOLS=("docker" "docker-compose" "kubectl" "helm" "terraform" "make" "git")

MISSING_TOOLS=()

for tool in "${TOOLS[@]}"; do
  if ! command -v "$tool" &>/dev/null; then
    MISSING_TOOLS+=("$tool")
  else
    # Получаем версию для логирования
    VERSION=$("$tool" --version 2>/dev/null | head -n 1 || echo "unknown")
    echo "  ✅ $tool: $VERSION"
  fi
done

if [ ${#MISSING_TOOLS[@]} -ne 0 ]; then
  echo "❌ Отсутствуют необходимые инструменты: ${MISSING_TOOLS[*]}"
  echo "💡 Установите их перед началом работы с шаблоном."
  exit 1
fi

echo "✅ Все необходимые инструменты установлены и доступны."
