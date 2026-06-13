# ============================================================================
# MAKEFILE: Security Scanning Orchestration
# ОПИСАНИЕ: Оркестрация команд для запуска сканеров безопасности
# ВЕРСИЯ: 1.0.0
# ============================================================================

.PHONY: help scan-trivy-image scan-trivy-iac scan-checkov scan-all

help: ## Показать список доступных команд безопасности
	@echo "Доступные команды безопасности:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

scan-trivy-image: ## Сканирование Docker образа на уязвимости (требует аргумент IMAGE)
	@./scanning/trivy/trivy-image-scan.sh $(IMAGE)

scan-trivy-iac: ## Сканирование IaC (Terraform/K8s) на misconfigurations
	@./scanning/trivy/trivy-iac-scan.sh .

scan-checkov: ## Сканирование IaC с помощью Checkov
	@./scanning/checkov/checkov-scan.sh . .checkov.yaml

scan-all: scan-trivy-iac scan-checkov ## Запуск всех IaC сканеров безопасности
	@echo "✅ Все сканирования безопасности успешно завершены."
