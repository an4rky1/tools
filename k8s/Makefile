# ============================================================================
# MAKEFILE: Kubernetes Deployment & Management
# ОПИСАНИЕ: Оркестрация команд для управления Helm чартами и манифестами
# ВЕРСИЯ: 2.0.0
# ============================================================================

.PHONY: help lint deploy-local deploy-production kubeconfig clean namespaces rbac
.PHONY: infra-deps infra-install infra-upgrade infra-local

help: ## Показать список доступных команд
	@echo "Доступные команды:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

lint: ## Проверка всех Helm чартов (helm lint)
	@./scripts/helm-lint.sh

deploy-local: ## Деплой в локальное окружение (Minikube)
	@./scripts/deploy-local.sh

deploy-production: ## Деплой в Production через ArgoCD
	@./scripts/deploy-production.sh

kubeconfig: ## Генерация kubeconfig для EKS
	@./scripts/generate-kubeconfig.sh

infra-deps: ## Подтянуть upstream-зависимости umbrella chart
	@echo "🔧 Подтягивание зависимостей infrastructure chart..."
	@helm dependency update charts/infrastructure/

infra-local: infra-deps ## Установить/обновить infrastructure umbrella (local profile)
	@echo "🏗️ Установка infrastructure umbrella (local)..."
	@helm upgrade --install infrastructure charts/infrastructure/ \
		--values charts/infrastructure/values-local.yaml \
		--create-namespace

infra-production: infra-deps ## Установить/обновить infrastructure umbrella (production profile)
	@echo "🏗️ Установка infrastructure umbrella (production)..."
	@helm upgrade --install infrastructure charts/infrastructure/ \
		--values charts/infrastructure/values.yaml \
		--create-namespace

namespaces: ## Применение манифестов неймспейсов
	@kubectl apply -f manifests/namespaces/

rbac: ## Применение манифестов RBAC
	@kubectl apply -f manifests/rbac/

clean: ## Очистка локальных артефактов (keeps cluster running)
	@rm -rf charts/*/tmp charts/*/charts charts/*/Chart.lock
	@rm -f tfplan
	@echo "🧹 Локальные временные файлы очищены."
