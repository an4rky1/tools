# ============================================================================
# MAKEFILE: Kubernetes Deployment & Management
# ОПИСАНИЕ: Оркестрация команд для управления Helm чартами и манифестами
# ВЕРСИЯ: 1.0.0
# ============================================================================

.PHONY: help lint deploy-local deploy-production kubeconfig clean namespaces rbac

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

namespaces: ## Применение манифестов неймспейсов
	@kubectl apply -f manifests/namespaces/

rbac: ## Применение манифестов RBAC
	@kubectl apply -f manifests/rbac/

clean: ## Очистка локальных артефактов (keeps cluster running)
	@rm -rf charts/*/tmp
	@rm -f tfplan
	@echo "🧹 Локальные временные файлы очищены."
