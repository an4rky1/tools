# NestJS Base Docker Image

Этот каталог содержит конфигурацию для сборки production-ready Docker образов NestJS микросервисов.

## Особенности

- **Multi-stage build**: Отделение этапа сборки (с devDependencies) от финального образа.
- **Minimal footprint**: Использование `node:20-alpine` для минимизации поверхности атаки и размера образа (~150MB).
- **Security**: Запуск от имени непривилегированного пользователя `node` (UID 1000), а не `root`.
- **Healthcheck**: Встроенный скрипт проверки доступности приложения для оркестраторов (Kubernetes, Docker Compose).

## Сборка образа

```bash
# Из корня репозитория
docker build -f docker/services/nestjs-base/Dockerfile -t nestjs-service:local .
```
