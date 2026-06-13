# ============================================================================
# MAKEFILE: Root Orchestrator
# ОПИСАНИЕ: Единая точка входа для управления всем DevOps шаблоном
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Делегирование задач в соответствующие поддиректории
# ============================================================================

.PHONY: help setup-local setup-aws validate-all clean pre-commit-install

# Переменные по умолчанию
ENV ?= local

help: ## Показать список доступных команд
	@echo "🚀 NestJS Microservices DevOps Template"
	@echo "========================================"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

setup-local: ## Полная настройка локального окружения (Docker + Minikube)
	@echo "⚙️ Настройка локального окружения..."
	@./scripts/setup-local.sh

setup-aws: ## Подготовка AWS окружения (S3 backend, DynamoDB locks)
	@echo "⚙️ Подготовка AWS окружения..."
	@./scripts/setup-aws.sh

validate-all: ## Глобальная валидация всего репозитория (Terraform, Helm, YAML, Bash)
	@echo "🛡️ Запуск глобальной валидации..."
	@./scripts/validate-all.sh

pre-commit-install: ## Установка pre-commit хуков
	@echo "🪝 Установка pre-commit хуков..."
	@pre-commit install
	@echo "✅ Pre-commit хуки установлены."

clean: ## Очистка всех временных файлов и остановка локальных сервисов
	@echo "🧹 Очистка окружения..."
	@make -C docker clean || true
	@make -C infra clean || true
	@rm -rf .terraform/ || true
	@rm -f tfplan || true
	@echo "✅ Очистка завершена."
