#!/bin/sh
# ============================================================================
# СКРИПТ: Healthcheck
# ОПИСАНИЕ: Проверка доступности NestJS приложения через HTTP GET
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Использование wget (встроен в Alpine), строгие таймауты, корректные exit-коды
# ============================================================================

# URL эндпоинта здоровья (согласуется с NestJS HealthCheckService)
HEALTH_URL="http://localhost:3000/health"

# Таймаут соединения и ожидания ответа (секунды)
CONNECT_TIMEOUT=2
MAX_TIME=5

# Выполняем запрос в тихом режиме
# -q: не выводить прогресс
# --spider: не скачивать тело ответа, только проверить заголовок
# --timeout: максимальное время выполнения
wget -q --spider --timeout=${CONNECT_TIMEOUT}:${MAX_TIME} "${HEALTH_URL}"

# $? возвращает 0 при успехе, 1-8 при ошибках wget
EXIT_CODE=$?

if [ ${EXIT_CODE} -eq 0 ]; then
  exit 0
else
  # Логируем ошибку в stdout Docker для последующего анализа (kubectl logs)
  echo "Healthcheck failed: HTTP GET ${HEALTH_URL} returned exit code ${EXIT_CODE}" >&2
  exit 1
fi
