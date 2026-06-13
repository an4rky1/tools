# OpenTelemetry Configuration

Унифицированный сбор телеметрии (метрики, логи, трейсы) с последующей маршрутизацией в специализированные бэкенды.

## Архитектура

1. **Приложение (NestJS)**: Генерирует сигналы (OTLP) и отправляет их в `otel-collector`.
2. **OTEL Collector**: Принимает данные, обогащает их атрибутами ресурса (batch, resource processor) и экспортирует:
   - Трейсы → Jaeger
   - Метрики → Prometheus (через Remote Write)
   - Логи → Loki
3. **Визуализация**: Grafana агрегирует данные из всех трех источников.

## Инструментация NestJS

Файл `instrumentation/nestjs.ts` содержит готовый код для инициализации OpenTelemetry.
Для его использования:

1. Установите зависимости: `npm install @opentelemetry/sdk-node @opentelemetry/instrumentation-http @opentelemetry/instrumentation-nestjs-core`
2. Импортируйте и вызовите `import './instrumentation/nestjs'` в самом начале файла `main.ts`.
