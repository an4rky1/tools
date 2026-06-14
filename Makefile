# ============================================================================
# MAKEFILE: Root Orchestrator
# ОПИСАНИЕ: Единая точка входа для управления всем DevOps шаблоном
# ВЕРСИЯ: 2.0.0
# ПРИНЦИП: Делегирование задач в соответствующие поддиректории
# ============================================================================

.PHONY: help setup-local setup-aws validate-all clean pre-commit-install destroy-all
.PHONY: test test-terraform test-kubernetes test-security test-integration
.PHONY: lint lint-yaml lint-markdown
.PHONY: catalog-validate catalog-generate
.PHONY: secrets-validate secrets-encrypt secrets-decrypt
.PHONY: platform-generate docs-adr helm-bump mesh-install mesh-uninstall

# Переменные по умолчанию
ENV ?= local

help: ## Показать список доступных команд
	@echo "🚀 NestJS Microservices DevOps Template v2.0"
	@echo "============================================="
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-25s\033[0m %s\n", $$1, $$2}'

# ============================================================================
# SETUP
# ============================================================================

setup-local: ## Полная настройка локального окружения (Docker + Minikube)
	@echo "⚙️ Настройка локального окружения..."
	@./scripts/setup-local.sh

setup-aws: ## Подготовка AWS окружения (S3 backend, DynamoDB locks)
	@echo "⚙️ Подготовка AWS окружения..."
	@./scripts/setup-aws.sh

pre-commit-install: ## Установка pre-commit хуков
	@echo "🪝 Установка pre-commit хуков..."
	@pre-commit install
	@echo "✅ Pre-commit хуки установлены."

# ============================================================================
# VALIDATION
# ============================================================================

validate-all: ## Глобальная валидация всего репозитория
	@echo "🛡️ Запуск глобальной валидации..."
	@./scripts/validate-all.sh

lint: lint-yaml lint-markdown ## Запуск всех линтеров

lint-yaml: ## YAML-линтер (yamllint)
	@echo "📐 Проверка YAML..."
	@yamllint -c .yamllint.yml .

lint-markdown: ## Markdown-линтер (markdownlint)
	@echo "📐 Проверка Markdown..."
	@markdownlint -c .markdownlint.json .

# ============================================================================
# TESTS
# ============================================================================

test: test-kubernetes test-security test-integration ## Запуск всех тестов

test-terraform: ## Terratest — тесты Terraform-модулей
	@echo "🧪 Terratest: проверка модулей..."
	@cd tests/terraform && go test -v -timeout 30m -run "."

test-kubernetes: ## Conftest — валидация Helm-шаблонов
	@echo "🧪 Conftest: проверка Helm-чартов..."
	@./tests/kubernetes/policy_test.sh

test-security: ## OPA test — unit-тесты Rego-политик
	@echo "🧪 OPA: тестирование политик..."
	@./tests/security/opa_test.sh

test-integration: ## Интеграционные тесты MiniStack
	@echo "🧪 Интеграционные тесты MiniStack..."
	@./tests/integration/ministack_test.sh

# ============================================================================
# CATALOG
# ============================================================================

catalog-validate: ## Валидация Backstage catalog-info.yaml файлов
	@echo "📋 Валидация каталога..."
	@./scripts/catalog/validate-catalog.sh

catalog-generate: ## Генерация документации каталога
	@echo "📋 Генерация документации каталога..."
	@./scripts/catalog/generate-catalog-docs.sh

# ============================================================================
# SECRETS
# ============================================================================

secrets-validate: ## Проверка целостности SOPS-зашифрованных файлов
	@echo "🔐 Проверка SOPS-секретов..."
	@for f in secrets/sops/encrypted/*.yaml; do \
		if [ -f "$$f" ]; then \
			echo "  → $$(basename $$f)"; \
			sops --decrypt "$$f" > /dev/null 2>&1 && echo "    ✅ OK" || echo "    ❌ Ошибка"; \
		fi; \
	done

secrets-encrypt: ## Зашифровать все незашифрованные секреты через SOPS
	@echo "🔐 Шифрование секретов..."
	@for f in secrets/sops/encrypted/*.yaml; do \
		if [ -f "$$f" ] && ! grep -q "sops:" "$$f" 2>/dev/null; then \
			echo "  → $$(basename $$f)"; \
			sops --encrypt --in-place "$$f"; \
		fi; \
	done

secrets-decrypt: ## Расшифровать SOPS-секреты для редактирования
	@echo "🔐 Расшифровка секретов..."
	@for f in secrets/sops/encrypted/*.yaml; do \
		if [ -f "$$f" ]; then \
			echo "  → $$(basename $$f)"; \
			sops --decrypt --in-place "$$f"; \
		fi; \
	done

# ============================================================================
# PLATFORM
# ============================================================================

platform-generate: ## Генерация Crossplane Composition документации
	@echo "🏗️ Генерация документации Crossplane..."
	@echo "  → Definitions: platform/crossplane/definitions/"
	@for f in platform/crossplane/definitions/*.yaml; do \
		echo "  - $$(basename $$f)"; \
	done
	@echo "  → Compositions: platform/crossplane/compositions/"
	@for f in platform/crossplane/compositions/*.yaml; do \
		echo "  - $$(basename $$f)"; \
	done

# ============================================================================
# HELM
# ============================================================================

helm-bump: ## Bump patch version of base-service Helm chart
	@./scripts/helm-version-bump.sh

# ============================================================================
# SERVICE MESH
# ============================================================================

mesh-install: ## Install Istio service mesh
	@helm repo add istio https://istio-release.storage.googleapis.com/charts || true
	@helm repo update
	@helm install istio-base istio/base -n istio-system --create-namespace
	@helm install istiod istio/istiod -n istio-system --wait
	@helm install istio-ingressgateway istio/gateway -n istio-system --wait

mesh-uninstall: ## Uninstall Istio service mesh
	@helm uninstall istio-ingressgateway -n istio-system || true
	@helm uninstall istiod -n istio-system || true
	@helm uninstall istio-base -n istio-system || true
	@helm repo remove istio || true
# ============================================================================
# ============================================================================

docs-adr: ## Показать список Architecture Decision Records
	@echo "📝 Architecture Decision Records:"
	@for f in docs/adr/[0-9]*.md; do \
		if [ -f "$$f" ]; then \
			title=$$(head -1 "$$f" | sed 's/^# //'); \
			echo "  - $$(basename $$f .md): $$title"; \
		fi; \
	done

# ============================================================================
# CLEANUP
# ============================================================================

clean: ## Очистка всех временных файлов и остановка локальных сервисов
	@echo "🧹 Очистка окружения..."
	@make -C docker clean || true
	@make -C infra clean || true
	@rm -rf .terraform/ || true
	@rm -f tfplan || true
	@echo "✅ Очистка завершена."


# ============================================================================
# DESTROY
# ============================================================================

destroy-all: ## Destroy all Terraform environments (prod and dr)
	@echo "💥 Destroying production and DR environments..."
	@cd infra/environments/production && terraform init -backend=false && terraform destroy -auto-approve
	@cd infra/environments/dr && terraform init -backend=false && terraform destroy -auto-approve
	@echo "✅ Destroy complete."
