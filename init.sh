#!/usr/bin/env bash
# ============================================================================
# СКРИПТ: Генерация структуры DevOps шаблона
# ОПИСАНИЕ: Создает все директории и файлы для Production-Ready DevOps Template
# ВЕРСИЯ: 1.0.0
# ============================================================================

set -e # Остановить выполнение при любой ошибке

echo "🚀 Начало генерации структуры проекта..."

# ------------------------------------------------------------------------------
# 1. СОЗДАНИЕ ДИРЕКТОРИЙ (mkdir -p)
# ------------------------------------------------------------------------------
echo "📁 Создание директорий..."

mkdir -p infra/modules/{vpc,eks,rds,elasticache,msk,alb,s3,security-groups}
mkdir -p infra/modules/iam/policies
mkdir -p infra/environments/{local,production}
mkdir -p infra/global/{route53,acm}
mkdir -p infra/policies/service-role-policies
mkdir -p infra/scripts

mkdir -p k8s/charts/base-service/templates
mkdir -p k8s/charts/infra-services/{argocd,cert-manager,ingress-nginx,external-dns,metrics-server,cluster-autoscaler,external-secrets}
mkdir -p k8s/argocd-apps/templates
mkdir -p k8s/manifests/{namespaces,rbac}
mkdir -p k8s/scripts

mkdir -p .github/workflows
mkdir -p .github/actions/{setup-environment,build-push-docker,run-tests,security-scan,terraform-plan,terraform-apply,deploy-helm,notify-slack}

mkdir -p monitoring/prometheus/{rules,alertmanager}
mkdir -p monitoring/grafana/dashboards
mkdir -p monitoring/loki/promtail
mkdir -p monitoring/jaeger
mkdir -p monitoring/opentelemetry/{collector,instrumentation}
mkdir -p monitoring/scripts

mkdir -p security/terraform/{waf,shield,guardduty,security-hub,kms,iam-audit}
mkdir -p security/kubernetes/network-policies/app-specific
mkdir -p security/kubernetes/rbac/{service-accounts,roles,bindings}
mkdir -p security/kubernetes/secrets/external-secrets
mkdir -p security/kubernetes/pod-security
mkdir -p security/kubernetes/falco/rules
mkdir -p security/scanning/{trivy,checkov,sonarqube}
mkdir -p security/policies
mkdir -p security/scripts

mkdir -p docker/services/nestjs-base
mkdir -p docker/localstack
mkdir -p docker/minikube
mkdir -p docker/scripts

mkdir -p catalog/services/{api-gateway,user-service,order-service,notification-service}
mkdir -p catalog/components/{terraform-infra,helm-charts,argo-cd}
mkdir -p catalog/resources/{rds-postgresql,elasticache-redis,msk-kafka}
mkdir -p catalog/systems
mkdir -p catalog/domains

mkdir -p platform/crossplane/{providers,compositions,claims,definitions}

mkdir -p secrets/{external-secrets,sops/{encrypted,keys},vault,templates}

mkdir -p tests/{terraform,kubernetes,security,integration}

mkdir -p docs/adr

mkdir -p scripts/catalog

mkdir -p docs
mkdir -p scripts

# ------------------------------------------------------------------------------
# 2. СОЗДАНИЕ ФАЙЛОВ (touch)
# ------------------------------------------------------------------------------
echo "📄 Создание файлов..."

# --- ФАЗА 1: INFRA ---
touch infra/modules/vpc/{main.tf,variables.tf,outputs.tf,README.md}
touch infra/modules/eks/{main.tf,variables.tf,outputs.tf,README.md}
touch infra/modules/rds/{main.tf,variables.tf,outputs.tf,README.md}
touch infra/modules/elasticache/{main.tf,variables.tf,outputs.tf,README.md}
touch infra/modules/msk/{main.tf,variables.tf,outputs.tf,README.md}
touch infra/modules/alb/{main.tf,variables.tf,outputs.tf,README.md}
touch infra/modules/iam/{main.tf,variables.tf,outputs.tf,README.md}
touch infra/modules/iam/policies/{eks-cluster-policy.json,eks-node-policy.json,app-s3-access.json,app-secrets-access.json}
touch infra/modules/s3/{main.tf,variables.tf,outputs.tf,README.md}
touch infra/modules/security-groups/{main.tf,variables.tf,outputs.tf,README.md}

touch infra/environments/local/{main.tf,variables.tf,terraform.tfvars,backend.tf,provider.tf}
touch infra/environments/production/{main.tf,variables.tf,terraform.tfvars,backend.tf,provider.tf}

touch infra/global/route53/{main.tf,variables.tf,outputs.tf}
touch infra/global/acm/{main.tf,variables.tf,outputs.tf}

touch infra/policies/service-role-policies/{rds-enhanced-monitoring.json,eks-cni-policy.json}
touch infra/scripts/{init-localstack.sh,plan.sh,apply.sh,validate.sh}
touch infra/{Makefile,.terraform-version,README.md}

# --- ФАЗА 2: KUBERNETES ---
touch k8s/charts/base-service/templates/{_helpers.tpl,deployment.yaml,service.yaml,hpa.yaml,pdb.yaml,serviceaccount.yaml,ingress.yaml,networkpolicy.yaml,configmap.yaml,secret.yaml,NOTES.txt}
touch k8s/charts/base-service/{values.yaml,values-local.yaml,values-production.yaml,Chart.yaml,README.md}

touch k8s/charts/infra-services/argocd/{values.yaml,README.md}
touch k8s/charts/infra-services/cert-manager/{values.yaml,README.md}
touch k8s/charts/infra-services/ingress-nginx/{values.yaml,README.md}
touch k8s/charts/infra-services/external-dns/{values.yaml,README.md}
touch k8s/charts/infra-services/metrics-server/{values.yaml,README.md}
touch k8s/charts/infra-services/cluster-autoscaler/{values.yaml,README.md}
touch k8s/charts/infra-services/external-secrets/{values.yaml,README.md}

touch k8s/argocd-apps/templates/{_helpers.tpl,application.yaml,project.yaml,app-of-apps.yaml}
touch k8s/argocd-apps/{values.yaml,values-local.yaml,values-production.yaml,Chart.yaml,README.md}

touch k8s/manifests/namespaces/{production.yaml,staging.yaml,monitoring.yaml}
touch k8s/manifests/rbac/{service-accounts.yaml,roles.yaml,bindings.yaml}
touch k8s/scripts/{deploy-local.sh,deploy-production.sh,helm-lint.sh,generate-kubeconfig.sh}
touch k8s/{Makefile,README.md}

# --- ФАЗА 3: CI/CD ---
touch .github/workflows/{ci.yml,cd-staging.yml,cd-production.yml,terraform-plan.yml,terraform-apply.yml,helm-lint.yml,security-scan.yml,destroy-review.yml,dependency-update.yml}
touch .github/actions/setup-environment/action.yml
touch .github/actions/build-push-docker/action.yml
touch .github/actions/run-tests/action.yml
touch .github/actions/security-scan/action.yml
touch .github/actions/terraform-plan/action.yml
touch .github/actions/terraform-apply/action.yml
touch .github/actions/deploy-helm/action.yml
touch .github/actions/notify-slack/action.yml
touch .github/{CODEOWNERS,dependabot.yml,README.md}

# --- ФАЗА 4: MONITORING ---
touch monitoring/prometheus/rules/{nestjs-apps.yml,kubernetes.yml,postgresql.yml,redis.yml,kafka.yml,infrastructure.yml}
touch monitoring/prometheus/alertmanager/config.yml
touch monitoring/prometheus/{values.yaml,README.md}

touch monitoring/grafana/dashboards/{nestjs-overview.json,kubernetes-cluster.json,postgresql.json,redis.json,kafka.json,ingress-nginx.json,cost-analysis.json,slo-dashboard.json}
touch monitoring/grafana/{values.yaml,datasource.yaml,README.md}

touch monitoring/loki/promtail/values.yaml
touch monitoring/loki/{values.yaml,README.md}
touch monitoring/jaeger/{values.yaml,README.md}

touch monitoring/opentelemetry/collector/{config.yaml,deployment.yaml}
touch monitoring/opentelemetry/instrumentation/nestjs.ts
touch monitoring/opentelemetry/README.md

touch monitoring/scripts/{install-monitoring.sh,port-forward-grafana.sh,test-alerts.sh}
touch monitoring/{Makefile,README.md}

# --- ФАЗА 5: SECURITY ---
touch security/terraform/waf/{main.tf,variables.tf,outputs.tf}
touch security/terraform/shield/main.tf
touch security/terraform/guardduty/main.tf
touch security/terraform/security-hub/main.tf
touch security/terraform/kms/{main.tf,variables.tf,outputs.tf}
touch security/terraform/iam-audit/main.tf

touch security/kubernetes/network-policies/{default-deny-all.yaml,allow-dns.yaml,allow-ingress.yaml,allow-monitoring.yaml}
touch security/kubernetes/network-policies/app-specific/{api-gateway.yaml,user-service.yaml,order-service.yaml}
touch security/kubernetes/rbac/service-accounts/{api-gateway-sa.yaml,user-service-sa.yaml,order-service-sa.yaml}
touch security/kubernetes/rbac/roles/{app-reader-role.yaml,app-writer-role.yaml}
touch security/kubernetes/rbac/bindings/{api-gateway-binding.yaml,user-service-binding.yaml,order-service-binding.yaml}
touch security/kubernetes/secrets/external-secrets/{secret-store.yaml,external-secret.yaml,README.md}
touch security/kubernetes/pod-security/{pod-security-standards.yaml,README.md}
touch security/kubernetes/falco/rules/custom-rules.yaml
touch security/kubernetes/falco/{values.yaml,README.md}

touch security/scanning/trivy/{trivy-image-scan.sh,trivy-iac-scan.sh,.trivyignore}
touch security/scanning/checkov/{checkov-scan.sh,.checkov.yaml}
touch security/scanning/sonarqube/sonar-project.properties

touch security/policies/{allowed-repos.rego,required-labels.rego,resource-limits.rego,allowed-images.rego,README.md}
touch security/scripts/{apply-security.sh,audit-rbac.sh,rotate-secrets.sh}
touch security/{Makefile,README.md}

# --- ФАЗА 6: DOCKER / LOCAL DEV ---
touch docker/services/nestjs-base/{Dockerfile,.dockerignore,healthcheck.sh,README.md}
touch docker/services/docker-compose.services.yml
touch docker/localstack/{docker-compose.yml,init-aws.sh,README.md}
touch docker/minikube/{start.sh,stop.sh,README.md}
touch docker/scripts/{build-all.sh,push-to-ecr.sh,scan-images.sh,cleanup.sh}
touch docker/{Makefile,README.md}

# --- Stub-файлы для локальной сборки ---
mkdir -p src
touch src/main.ts
touch package.json
touch package-lock.json
touch tsconfig.json

# --- ФАЗА 7: ROOT & DOCS ---
touch docs/{architecture.md,runbook.md,onboarding.md,migration-local-to-aws.md,disaster-recovery.md,cost-optimization.md,security-checklist.md,troubleshooting.md}
# --- ФАЗА 8: CATALOG ---
touch catalog/catalog-info.yaml
touch catalog/systems/{platform.yaml,business.yaml}
touch catalog/domains/ecommerce.yaml
touch catalog/services/api-gateway/catalog-info.yaml
touch catalog/services/user-service/catalog-info.yaml
touch catalog/services/order-service/catalog-info.yaml
touch catalog/services/notification-service/catalog-info.yaml
touch catalog/components/terraform-infra/catalog-info.yaml
touch catalog/components/helm-charts/catalog-info.yaml
touch catalog/components/argo-cd/catalog-info.yaml
touch catalog/resources/rds-postgresql/catalog-info.yaml
touch catalog/resources/elasticache-redis/catalog-info.yaml
touch catalog/resources/msk-kafka/catalog-info.yaml
touch catalog/README.md

# --- ФАЗА 9: PLATFORM (Crossplane) ---
touch platform/crossplane/{provider.yaml,provider-config.yaml,README.md}
touch platform/crossplane/definitions/{xpostgresql.yaml,xredis.yaml,xkafka.yaml}
touch platform/crossplane/compositions/{postgresql.yaml,redis.yaml,kafka.yaml}
touch platform/crossplane/claims/{postgresql-claim.yaml,redis-claim.yaml}

# --- ФАЗА 10: SECRETS ---
touch secrets/external-secrets/{cluster-secret-store.yaml,push-secret.yaml,external-secret-template.yaml}
touch secrets/sops/{.sops.yaml,README.md}
touch secrets/sops/encrypted/example-secret.yaml
touch secrets/vault/{agent-injector.yaml,README.md}
touch secrets/templates/secret.yaml.tpl
touch secrets/README.md

# --- ФАЗА 11: TESTS ---
touch tests/terraform/{vpc_test.go,eks_test.go,go.mod}
touch tests/kubernetes/{conftest_helm.yaml,policy_test.sh}
touch tests/security/{opa_test.sh}
touch tests/integration/{localstack_test.sh}
touch tests/README.md

# --- ФАЗА 12: ADR ---
touch docs/adr/{README.md,001-choose-eks-over-ecs.md,002-choose-argocd-for-gitops.md,003-choose-istio-for-service-mesh.md,004-choose-terraform-over-crossplane.md}

# --- ROOT CONFIG FILES ---
touch .editorconfig
touch .yamllint.yml
touch .terraform-docs.yml
touch .markdownlint.json
touch .prettierrc.json
touch .trivyignore
touch renovate.json

touch scripts/{setup-local.sh,setup-aws.sh,validate-all.sh,generate-docs.sh,pre-commit.sh}
touch .gitignore
touch .pre-commit-config.yaml
touch Makefile
touch LICENSE
touch README.md

# ------------------------------------------------------------------------------
# 3. ЗАВЕРШЕНИЕ И РАЗРЕШЕНИЯ
# ------------------------------------------------------------------------------
echo "✅ Структура успешно создана!"
echo "🔧 Установка прав на выполнение для bash-скриптов..."

find . -name "*.sh" -type f -exec chmod +x {} \;

echo "📊 Статистика:"
echo "   Директорий создано: $(find . -type d | wc -l)"
echo "   Файлов создано: $(find . -type f | wc -l)"
echo ""
echo "💡 Следующие шаги:"
echo "   1. Перейдите в корень проекта: cd ."
echo "   2. Инициализируйте git: git init"
echo "   3. Начните заполнять файлы согласно промпту (Фаза 1.1 и далее)."
