# MiniStack Development Environment

Этот каталог содержит конфигурацию для эмуляции сервисов AWS с помощью MiniStack + реальных контейнеров Postgres и Redis.

## Структура

- `docker-compose.yml`: MiniStack + Redis + Postgres.
- `init-aws.sh`: Скрипт инициализации (создает S3 бакет, секреты при старте).

## Быстрый старт

```bash
docker compose -f ministack/docker-compose.yml up -d
```

Проверка:
```bash
curl http://localhost:4566/_ministack/health
```
