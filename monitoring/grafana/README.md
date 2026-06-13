# Grafana Dashboards Configuration

Этот каталог содержит конфигурацию для автоматического предоставления (provisioning) дашбордов Grafana в стеке мониторинга.

## 📂 Структура

- `values.yaml`: Helm-конфигурация для развертывания Grafana с включенным sidecar-ом.
- `datasource.yaml`: ConfigMap для автоматического добавления Prometheus как источника данных.
- `dashboards/`: Коллекция JSON-дашбордов, которые будут автоматически загружены Grafana.

## 🚀 Установка и применение

### 1. Применение datasource и дашбордов

После установки `kube-prometheus-stack`, примените ConfigMaps:

```bash
kubectl apply -f datasource.yaml

# Для каждого дашборда создаем ConfigMap с правильной меткой
for file in dashboards/*.json; do
  name=$(basename "$file" .json)
  kubectl create configmap "grafana-dashboard-$name" \
    --from-file="$name.json"="$file" \
    --namespace monitoring \
    --dry-run=client -o yaml | kubectl apply -f -
done
```
