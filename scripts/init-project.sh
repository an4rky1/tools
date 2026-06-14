#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Инициализация проекта
# ОПИСАНИЕ: Замена всех placeholder-ов под реальный проект
# ВЕРСИЯ: 1.0.0
# ИСПОЛЬЗОВАНИЕ:
#   ./scripts/init-project.sh
#   ./scripts/init-project.sh --project myapp --account 123456789012 --domain myapp.com
# ============================================================================

set -euo pipefail

# ----------------------------------------------------------------------------
# ПАРАМЕТРЫ ПО УМОЛЧАНИЮ
# ----------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

# ----------------------------------------------------------------------------
# ПАРСИНГ АРГУМЕНТОВ
# ----------------------------------------------------------------------------
while [[ $# -gt 0 ]]; do
  case $1 in
    --project)     PROJECT_NAME="$2"; shift 2 ;;
    --account)     AWS_ACCOUNT_ID="$2"; shift 2 ;;
    --domain)      DOMAIN_NAME="$2"; shift 2 ;;
    --region)      AWS_REGION="$2"; shift 2 ;;
    --force|-f)    FORCE=1; shift ;;
    --help|-h)     echo "Usage: $0 [--project NAME] [--account ID] [--domain DOMAIN] [--region REGION]"; exit 0 ;;
    *)             echo "Unknown option: $1"; exit 1 ;;
  esac
done

# ----------------------------------------------------------------------------
# ИНТЕРАКТИВНЫЙ ВВОД
# ----------------------------------------------------------------------------
if [[ -z "${PROJECT_NAME:-}" ]]; then
  read -r -p "Project name [nestjs-microservices]: " input
  PROJECT_NAME="${input:-nestjs-microservices}"
fi
PROJECT_SAFE="${PROJECT_NAME//-/_}"
PROJECT_PREFIX="${PROJECT_NAME}"

if [[ -z "${AWS_ACCOUNT_ID:-}" ]]; then
  read -r -p "AWS Account ID [123456789012]: " input
  AWS_ACCOUNT_ID="${input:-123456789012}"
fi

if [[ -z "${DOMAIN_NAME:-}" ]]; then
  read -r -p "Domain name [api.example.com]: " input
  DOMAIN_NAME="${input:-api.example.com}"
fi

if [[ -z "${AWS_REGION:-}" ]]; then
  read -r -p "AWS Region [us-east-1]: " input
  AWS_REGION="${input:-us-east-1}"
fi

echo ""
echo "╔══════════════════════════════════════════════════╗"
echo "║           PROJECT INITIALIZATION                ║"
echo "╠══════════════════════════════════════════════════╣"
echo "║ Project:    ${PROJECT_NAME}"
echo "║ Account:    ${AWS_ACCOUNT_ID}"
echo "║ Domain:     ${DOMAIN_NAME}"
echo "║ Region:     ${AWS_REGION}"
echo "╚══════════════════════════════════════════════════╝"
echo ""

if [[ -z "${FORCE:-}" ]]; then
  read -r -p "Continue? [Y/n]: " input
  case "$input" in
    n|N|no|NO) echo "Aborted."; exit 1 ;;
  esac
fi

# ----------------------------------------------------------------------------
# ПРОИЗВОДНЫЕ ЗНАЧЕНИЯ
# ----------------------------------------------------------------------------
CLUSTER_PROD="${PROJECT_NAME}-eks"
CLUSTER_STAGING="${PROJECT_NAME}-staging-eks"
CLUSTER_DR="${PROJECT_NAME}-dr-eks"
CLUSTER_LOCAL="${PROJECT_NAME}-local-eks"
NS_PROD="${PROJECT_NAME}-production"
NS_STAGING="${PROJECT_NAME}-staging"
NS_MONITORING="monitoring"
TF_BUCKET="${PROJECT_NAME}-tf-state-${AWS_ACCOUNT_ID}"
TF_LOCK_TABLE="${PROJECT_NAME}-tf-locks"
TF_BUCKET_PROD="${PROJECT_NAME}-tf-state-prod-${AWS_ACCOUNT_ID}"
VELERO_BUCKET="${PROJECT_NAME}-velero-backups-${AWS_ACCOUNT_ID}"
LOGS_BUCKET="${PROJECT_NAME}-production-logs-${AWS_ACCOUNT_ID}"
KARPENTER_QUEUE="${PROJECT_NAME}-karpenter-interruption"
IAM_PREFIX="${PROJECT_NAME}"

# ----------------------------------------------------------------------------
# ФУНКЦИЯ ЗАМЕНЫ
# ----------------------------------------------------------------------------
replace() {
  local pattern="$1" replacement="$2" description="$3"
  local count
  count=$(grep -rl "$pattern" "$SCRIPT_DIR" \
    --include='*.tf' --include='*.yaml' --include='*.yml' \
    --include='*.sh' --include='*.json' --include='*.md' \
    --include='*.rego' --include='*.ts' --include='*.properties' \
    --include='*.tpl' --include='*.dockerignore' --include='Dockerfile' \
    --include='.gitignore' --include='.pre-commit-config.yaml' \
    --include='.terraform-version' --include='.trivyignore' \
    --include='.checkov.yaml' --include='sonar-project.properties' \
    --include='Chart.yaml' --include='Makefile' --include='CODEOWNERS' \
    --include='dependabot.yml' --include='action.yml' \
    --exclude-dir='.git' 2>/dev/null | wc -l)

  if [[ "$count" -gt 0 ]]; then
    find "$SCRIPT_DIR" -type f \( \
      -name '*.tf' -o -name '*.yaml' -o -name '*.yml' \
      -o -name '*.sh' -o -name '*.json' -o -name '*.md' \
      -o -name '*.rego' -o -name '*.ts' -o -name '*.properties' \
      -o -name '*.tpl' -o -name '*.dockerignore' -o -name 'Dockerfile' \
      -o -name '.gitignore' -o -name '.pre-commit-config.yaml' \
      -o -name '.terraform-version' -o -name '.trivyignore' \
      -o -name '.checkov.yaml' -o -name 'sonar-project.properties' \
      -o -name 'Chart.yaml' -o -name 'Makefile' -o -name 'CODEOWNERS' \
      -o -name 'dependabot.yml' -o -name 'action.yml' \) \
      -not -path '*/.git/*' \
      -exec sed -i "s|$pattern|$replacement|g" {} +
    echo "   ✅ $description — $count files"
  else
    echo "   ⏭️  $description — no matches"
  fi
}

# ----------------------------------------------------------------------------
# ЗАМЕНА ПЛЕЙСХОЛДЕРОВ
# ----------------------------------------------------------------------------
echo "🔁 Replacing placeholders..."
echo ""

replace "123456789012" "$AWS_ACCOUNT_ID" "AWS Account ID"

replace "api.example.com" "$DOMAIN_NAME" "Domain name (production)"

replace "nestjs-microservices" "$PROJECT_NAME" "Project name"

replace "nestjs-production" "$NS_PROD" "Production namespace"

if [[ "$NS_STAGING" != "$NS_PROD" ]]; then
  replace "nestjs-staging" "$NS_STAGING" "Staging namespace"
fi

replace "nestjs-prod-eks" "$CLUSTER_PROD" "Production cluster name"

replace "nestjs-staging-eks" "$CLUSTER_STAGING" "Staging cluster name"

replace "nestjs-dr-eks" "$CLUSTER_DR" "DR cluster name"

replace "nestjs-local-eks" "$CLUSTER_LOCAL" "Local cluster name"

replace "nestjs-microservices-tf-state-prod-123456789012" "$TF_BUCKET_PROD" "Terraform state bucket (production)"

replace "nestjs-microservices-tf-state-123456789012" "$TF_BUCKET" "Terraform state bucket"

replace "nestjs-microservices-tf-locks" "$TF_LOCK_TABLE" "Terraform lock table"

replace "nestjs_microservices" "$PROJECT_SAFE" "Project name (snake_case)"

echo ""
echo "✅ Project initialization complete!"
echo ""
echo "📋 Post-deploy steps:"
echo "   1. Review changes: git diff --stat"
echo "   2. Commit: git add . && git commit -m \"init: ${PROJECT_NAME}\""
echo "   3. Create S3 backend: ./infra/scripts/bootstrap-state.sh ${PROJECT_NAME} ${AWS_REGION} ${AWS_ACCOUNT_ID}"
echo "   4. Deploy infra: cd infra/environments/production && terraform init && terraform apply"
echo "   5. Deploy Helm charts (see docs/disaster-recovery.md)"
