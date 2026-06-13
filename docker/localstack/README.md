# LocalStack Development Environment

Этот каталог содержит конфигурацию для эмуляции сервисов AWS с помощью LocalStack, обеспечивая идентичную разработку без затрат на реальные облачные ресурсы.

## 📂 Структура

- `docker-compose.yml`: Конфигурация контейнера LocalStack с пробросом портов и томов.
- `init-aws.sh`: Скрипт автоматической инициализации (создает S3 бакеты, секреты, KMS ключи и DynamoDB таблицу при старте).

## 🚀 Быстрый старт

### 1. Запуск LocalStack

Из корневой директории `docker/` выполните:

```bash
make up
# или напрямую:
docker compose -f localstack/docker-compose.yml up -d
```
