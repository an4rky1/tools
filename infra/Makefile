# ============================================================================
# MAKEFILE: Инфраструктура (Terraform)
# ОПИСАНИЕ: Оркестрация команд для локальной и production разработки
# ВЕРСИЯ: 1.0.0
# ============================================================================

.PHONY: help init plan apply validate clean fmt

# Переменная окружения по умолчанию
ENV ?= local
DIR := environments/$(ENV)

help: ## Показать список доступных команд
	@echo "Доступные команды:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'

init: ## Инициализация Terraform и LocalStack (только для ENV=local)
ifeq ($(ENV),local)
	@./scripts/init-localstack.sh
else
	@cd $(DIR) && terraform init -reconfigure
endif

plan: ## Генерация плана изменений
	@./scripts/plan.sh $(ENV)

apply: ## Применение плана изменений
	@./scripts/apply.sh $(ENV)

validate: ## Валидация синтаксиса и структуры всех модулей
	@./scripts/validate.sh

fmt: ## Форматирование всех .tf файлов
	@terraform fmt -recursive

clean: ## Очистка локальных файлов состояния и планов (только local)
	@rm -f environments/local/terraform.tfstate
	@rm -f environments/local/terraform.tfstate.backup
	@rm -f environments/local/tfplan
	@echo "🧹 Локальные файлы состояния очищены."
