# ============================================================================
# MAKEFILE: Docker Operations
# ОПИСАНИЕ: Оркестрация команд для сборки, запуска и сканирования образов
# ВЕРСИЯ: 1.0.0
# ============================================================================

.PHONY: help build up down scan push clean minikube-start minikube-stop ministack-up ministack-down

# Переменные по умолчанию
TAG ?= local-dev
REGION ?= us-east-1
ACCOUNT ?= 123456789012

help: ## Показать список доступных команд
	@echo "Доступные команды Docker:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'

build: ## Сборка всех локальных образов
	@./scripts/build-all.sh $(TAG)

up: ## Запуск стека микросервисов через docker-compose
	@docker compose -f services/docker-compose.services.yml up -d --build

down: ## Остановка и удаление контейнеров
	@docker compose -f services/docker-compose.services.yml down

scan: ## Сканирование образа на уязвимости (требует аргумент IMAGE, по умолчанию nestjs-service:local-dev)
	@./scripts/scan-images.sh $(IMAGE)

push: ## Отправка образа в AWS ECR (требует настроенных AWS креденшалов)
	@AWS_REGION=$(REGION) AWS_ACCOUNT_ID=$(ACCOUNT) ./scripts/push-to-ecr.sh $(TAG)

minikube-start: ## Запуск Minikube
	@./minikube/start.sh

minikube-stop: ## Остановка Minikube
	@./minikube/stop.sh

ministack-up: ## Запуск MiniStack AWS эмулятора
	@docker compose -f ministack/docker-compose.yml up -d

ministack-down: ## Остановка и удаление контейнеров MiniStack
	@docker compose -f ministack/docker-compose.yml down

clean: ## Удаление всех образов nestjs-* и остановка контейнеров
	@make down
	@make ministack-down || true
	@docker rmi $$(docker images -q "nestjs-*") 2>/dev/null || true
	@echo "🧹 Локальные образы NestJS очищены."
