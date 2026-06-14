#!/bin/bash
# ============================================================================
# СКРИПТ: generate-catalog-docs.sh
# ОПИСАНИЕ: Генерация документации сервис-каталога
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -euo pipefail

echo "📋 Генерация документации каталога..."
OUTPUT="catalog/INDEX.md"

cat > "$OUTPUT" << 'EOF'
# Service Catalog Index

Автоматически сгенерированный индекс компонентов платформы.

EOF

echo "## Services" >> "$OUTPUT"
for f in catalog/services/*/catalog-info.yaml; do
  service=$(basename "$(dirname "$f")")
  title=$(yq eval '.metadata.title // .metadata.name' "$f" 2>/dev/null)
  desc=$(yq eval '.metadata.description // ""' "$f" 2>/dev/null)
  echo "- **[$title]($(dirname "$f")/)** — $desc" >> "$OUTPUT"
done

echo "" >> "$OUTPUT"
echo "## Components" >> "$OUTPUT"
for f in catalog/components/*/catalog-info.yaml; do
  component=$(basename "$(dirname "$f")")
  title=$(yq eval '.metadata.title // .metadata.name' "$f" 2>/dev/null)
  desc=$(yq eval '.metadata.description // ""' "$f" 2>/dev/null)
  echo "- **[$title]($(dirname "$f")/)** — $desc" >> "$OUTPUT"
done

echo "" >> "$OUTPUT"
echo "## Resources" >> "$OUTPUT"
for f in catalog/resources/*/catalog-info.yaml; do
  resource=$(basename "$(dirname "$f")")
  title=$(yq eval '.metadata.title // .metadata.name' "$f" 2>/dev/null)
  desc=$(yq eval '.metadata.description // ""' "$f" 2>/dev/null)
  echo "- **[$title]($(dirname "$f")/)** — $desc" >> "$OUTPUT"
done

echo "✅ Сгенерирован $OUTPUT"
