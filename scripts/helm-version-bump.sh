#!/usr/bin/env bash
# ============================================================================
# SCRIPT: Helm Chart Version Bump
# DESCRIPTION: Bumps the patch version of a Helm chart's Chart.yaml.
# USAGE: ./helm-version-bump.sh [chart-path]
#        If chart-path is not provided, defaults to k8s/charts/base-service
# ============================================================================

set -euo pipefail

CHART_PATH="${1:-k8s/charts/base-service}"
CHART_FILE="${CHART_PATH}/Chart.yaml"

if [[ ! -f "${CHART_FILE}" ]]; then
  echo "Error: Chart.yaml not found at ${CHART_FILE}"
  exit 1
fi

# Extract current version
VERSION=$(yq e '.version' "${CHART_FILE}" 2>/dev/null || grep '^version:' "${CHART_FILE}" | awk '{print $2}')
if [[ -z "${VERSION}" ]]; then
  echo "Error: Could not determine version from ${CHART_FILE}"
  exit 1
fi

# Split version into major, minor, patch
IFS='.' read -r MAJOR MINOR PATCH <<< "${VERSION}"

# Bump patch
PATCH=$((PATCH + 1))
NEW_VERSION="${MAJOR}.${MINOR}.${PATCH}"

# Update Chart.yaml
if command -v yq >/dev/null 2>&1; then
  yq e ".version = \"${NEW_VERSION}\"" -i "${CHART_FILE}"
else
  sed -i "s/^version: .*/version: ${NEW_VERSION}/" "${CHART_FILE}"
fi

echo "Bumped ${CHART_PATH} from ${VERSION} to ${NEW_VERSION}"