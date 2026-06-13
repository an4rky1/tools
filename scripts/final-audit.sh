#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Final Audit
# ОПИСАНИЕ: Глобальная проверка репозитория на соответствие стандартам качества
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Zero Tolerance к плейсхолдерам, TODO и нарушению именование
# ============================================================================

set -euo pipefail

echo "🛡️ Запуск финального аудита репозитория..."
ERRORS=0

# 1. Проверка на запрещенные паттерны (плейсхолдеры, TODO, FIXME)
echo "🔍 Поиск запрещенных паттернов (<...>, TODO, FIXME, your_)..."
# Игнорируем сам этот скрипт и файлы .md, где слова могут упоминаться в контексте инструкций
if grep -rnwE 'infra|k8s|.github|monitoring|security|docker' \
  -e '<.*>' -e 'TODO' -e 'FIXME' -e 'your_' \
  --exclude-dir={.git,node_modules,dist} --exclude="*.md" --exclude="final-audit.sh" 2>/dev/null; then
  echo "❌ ОБНАРУЖЕНЫ ЗАПРЕЩЕННЫЕ ПАТТЕРНЫ! Проверьте вывод выше."
  ERRORS=$((ERRORS + 1))
else
  echo "✅ Запрещенные паттерны не найдены."
fi

# 2. Проверка консистентности именования проекта
echo "🔍 Проверка консистентности имени проекта (nestjs-microservices)..."
if ! grep -rq "nestjs-microservices" infra/ k8s/ .github/ monitoring/ security/ docker/ --exclude-dir={.git,node_modules}; then
  echo "⚠️ Предупреждение: Имя проекта 'nestjs-microservices' не найдено в ключевых директориях."
fi

# 3. Проверка наличия критически важных файлов
echo "🔍 Проверка наличия критических файлов манифеста..."
CRITICAL_FILES=(
  "infra/environments/production/main.tf"
  "k8s/charts/base-service/Chart.yaml"
  ".github/workflows/ci.yml"
  "monitoring/prometheus/values.yaml"
  "security/kubernetes/network-policies/default-deny-all.yaml"
  "docker/services/nestjs-base/Dockerfile"
  "Makefile"
  "README.md"
)

for file in "${CRITICAL_FILES[@]}"; do
  if [ ! -f "$file" ]; then
    echo "❌ Критический файл отсутствует: $file"
    ERRORS=$((ERRORS + 1))
  fi
done

if [ $ERRORS -eq 0 ]; then
  echo "🎉 ФИНАЛЬНЫЙ АУДИТ ПРОЙДЕН УСПЕШНО! Репозиторий готов к production."
else
  echo "❌ Аудит завершен с ошибками: $ERRORS. Требуется вмешательство."
  exit 1
fi
