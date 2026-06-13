# Monitoring & Observability Stack

Этот каталог содержит полную конфигурацию для обеспечения наблюдаемости (Observability) микросервисной архитектуры NestJS в Kubernetes.

## 📂 Структура

- `prometheus/`: Сбор метрик и алертинг (Prometheus + Alertmanager).
- `grafana/`: Визуализация метрик и дашборды.
- `loki/`: Агрегация и поиск по логам (Loki + Promtail).
- `jaeger/`: Распределенная трассировка запросов.
- `opentelemetry/`: Унифицированный сбор и маршрутизация телеметрии (OTEL Collector).
- `scripts/`: Утилиты для установки, доступа и тестирования.

## 🚀 Быстрый старт

### 1. Установка стека

```bash
make install
```
