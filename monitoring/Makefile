# ============================================================================
# MAKEFILE: Monitoring Stack Management
# ОПИСАНИЕ: Оркестрация команд для управления стеком наблюдаемости
# ВЕРСИЯ: 1.0.0
# ============================================================================

.PHONY: help install port-forward test-alerts clean

help: ## Показать список доступных команд
	@echo "Доступные команды:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

install: ## Установка всего стека мониторинга (Prometheus, Loki, Jaeger, OTEL)
	@cd scripts && ./install-monitoring.sh

port-forward: ## Открытие локального доступа к Grafana (localhost:8080)
	@cd scripts && ./port-forward-grafana.sh

test-alerts: ## Запуск теста для проверки срабатывания алертов
	@cd scripts && ./test-alerts.sh

clean: ## Удаление стека мониторинга (ОСТОРОЖНО: удаляет все данные!)
	@echo "⚠️ Удаление стека мониторинга..."
	@helm uninstall prometheus -n monitoring || true
	@helm uninstall loki -n monitoring || true
	@helm uninstall promtail -n monitoring || true
	@helm uninstall jaeger -n monitoring || true
	@kubectl delete configmap otel-collector-config -n monitoring || true
	@kubectl delete -f opentelemetry/collector/deployment.yaml -n monitoring || true
	@echo "✅ Стек мониторинга удален."
