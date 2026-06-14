#!/usr/bin/env bash
set -euo pipefail

OUTPUT="catalog/INDEX.md"

cat > "$OUTPUT" << 'EOF'
# Service Catalog Index

EOF

echo "## Services" >> "$OUTPUT"
for f in catalog/services/*/catalog-info.yaml; do
  [ -f "$f" ] || continue
  name=$(grep -A2 '^kind: Component' "$f" | grep 'name:' | head -1 | awk '{print $2}')
  title=$(grep 'title:' "$f" | head -1 | awk '{print $2}')
  desc=$(grep 'description:' "$f" | head -1 | sed 's/.*description: //')
  echo "- **${title:-$name}** — ${desc:-}" >> "$OUTPUT"
done

echo "" >> "$OUTPUT"
echo "## Components" >> "$OUTPUT"
for f in catalog/components/*/catalog-info.yaml; do
  [ -f "$f" ] || continue
  name=$(grep -A2 '^kind: Component' "$f" | grep 'name:' | head -1 | awk '{print $2}')
  title=$(grep 'title:' "$f" | head -1 | awk '{print $2}')
  desc=$(grep 'description:' "$f" | head -1 | sed 's/.*description: //')
  echo "- **${title:-$name}** — ${desc:-}" >> "$OUTPUT"
done

echo "" >> "$OUTPUT"
echo "## Resources" >> "$OUTPUT"
for f in catalog/resources/*/catalog-info.yaml; do
  [ -f "$f" ] || continue
  name=$(grep -A2 '^kind:' "$f" | grep 'name:' | head -1 | awk '{print $2}')
  title=$(grep 'title:' "$f" | head -1 | awk '{print $2}')
  desc=$(grep 'description:' "$f" | head -1 | sed 's/.*description: //')
  echo "- **${title:-$name}** — ${desc:-}" >> "$OUTPUT"
done

echo "✅ Сгенерирован $OUTPUT"
