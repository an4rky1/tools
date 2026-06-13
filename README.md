# 🚀 NestJS Microservices DevOps Template

Production-ready, fully automated infrastructure and deployment template for NestJS microservices running on Amazon EKS.

## 📋 Оглавление

- [Быстрый старт](#быстрый-старт)
- [Архитектура](#архитектура)
- [Структура репозитория](#структура-репозитория)
- [Документация](#документация)

## 🚀 Быстрый старт

### Локальная разработка

```bash
# 1. Клонирование и установка хуков
git clone https://github.com/nestjs-microservices/infra.git
cd infra
make pre-commit-install

# 2. Запуск локального окружения (LocalStack + Minikube)
make setup-local

# 3. Валидация всего кода
make validate-all
```
