# Prometheus & Alertmanager Configuration

Этот каталог содержит конфигурацию для стека мониторинга на базе `kube-prometheus-stack`.

## 📂 Структура

- `values.yaml`: Основная конфигурация Helm-чарта (ресурсы, хранение, ServiceMonitors).
- `rules/`: Кастомные правила алертинга, разделенные по доменам (NestJS, K8s, БД, Инфраструктура).
- `alertmanager/config.yml`: Маршрутизация уведомлений в Slack.

## 🚀 Установка

### 1. Добавление репозитория

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
```
