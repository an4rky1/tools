# ============================================================================
# DOCKERFILE: NestJS Base Production Image
# ОПИСАНИЕ: Multi-stage сборка для минимизации размера образа и повышения безопасности
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Security by Default (non-root user, minimal dependencies, healthcheck)
# ============================================================================

# ----------------------------------------------------------------------------
# ЭТАП 1: BUILDER (Сборка приложения)
# ----------------------------------------------------------------------------
FROM node:26-alpine AS builder

# Установка рабочих переменных
ENV NODE_ENV=development
WORKDIR /app

# Копирование файлов зависимостей для кеширования слоя npm install
COPY package*.json ./
COPY tsconfig*.json ./

# Установка всех зависимостей (включая devDependencies для сборки)
RUN npm ci

# Копирование исходного кода
COPY . .

# Сборка TypeScript в JavaScript
RUN npm run build

# ----------------------------------------------------------------------------
# ЭТАП 2: PRODUCTION (Финальный минимальный образ)
# ----------------------------------------------------------------------------
FROM node:26-alpine AS production

# Установка рабочих переменных для production
ENV NODE_ENV=production
ENV PORT=3000
WORKDIR /app

# Создание непривилегированного пользователя для запуска приложения
# (node пользователь уже существует в node:alpine образах, UID 1000)
USER node

# Копирование только необходимых артефактов из этапа builder
# --chown=node:node обеспечивает правильные права доступа
COPY --chown=node:node --from=builder /app/dist ./dist
COPY --chown=node:node --from=builder /app/package*.json ./
COPY --chown=node:node --from=builder /app/node_modules ./node_modules

# Копирование скрипта healthcheck и установка прав на выполнение
COPY --chown=node:node docker/services/nestjs-base/healthcheck.sh ./healthcheck.sh
RUN chmod +x ./healthcheck.sh

# Открытие порта, который использует приложение
EXPOSE 3000

# Настройка проверки жизнеспособности контейнера
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD ./healthcheck.sh || exit 1

# Команда запуска приложения
CMD ["node", "dist/main.js"]
