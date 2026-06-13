# Docker Configuration & Local Development

Этот каталог содержит конфигурацию для сборки, запуска и оркестрации Docker-образов NestJS микросервисов в локальной и CI/CD среде.

## 📂 Структура

```text
docker/
├── services/               # Dockerfile и compose-файлы для сервисов
│   ├── nestjs-base/        # Универсальный multi-stage образ
│   └── docker-compose.services.yml # Локальная оркестрация
├── localstack/             # Эмуляция AWS сервисов
├── minikube/               # Скрипты управления локальным K8s
├── scripts/                # Утилиты сборки, сканирования и очистки
├── Makefile                # Оркестратор Docker-команд
└── README.md               # Этот файл
```
