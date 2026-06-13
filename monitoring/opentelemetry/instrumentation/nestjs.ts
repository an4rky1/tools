/**
 * ============================================================================
 * NESTJS OPENTELEMETRY INSTRUMENTATION
 * ОПИСАНИЕ: Инициализация OpenTelemetry для NestJS приложения
 * ВЕРСИЯ: 1.0.0
 * ПРИНЦИП: Автоматическая инструментация HTTP, NestJS core и отправка в OTEL Collector
 * ============================================================================
 */

import { NodeSDK } from "@opentelemetry/sdk-node";
import { getResourceDetectors } from "@opentelemetry/resources";
import { SemanticResourceAttributes } from "@opentelemetry/semantic-conventions";
import { OTLPTraceExporter } from "@opentelemetry/exporter-trace-otlp-grpc";
import { OTLPMetricExporter } from "@opentelemetry/exporter-metrics-otlp-grpc";
import { PeriodicExportingMetricReader } from "@opentelemetry/sdk-metrics";
import { HttpInstrumentation } from "@opentelemetry/instrumentation-http";
import { NestInstrumentation } from "@opentelemetry/instrumentation-nestjs-core";

// 1. Определение ресурса (метаданные о сервисе)
const resource = getResourceDetectors()
  .detect()
  .merge(
    new Resource({
      [SemanticResourceAttributes.SERVICE_NAME]:
        process.env.npm_package_name || "nestjs-service",
      [SemanticResourceAttributes.SERVICE_VERSION]:
        process.env.npm_package_version || "1.0.0",
      [SemanticResourceAttributes.DEPLOYMENT_ENVIRONMENT]:
        process.env.NODE_ENV || "development",
    }),
  );

// 2. Настройка экспортеров (указывают на OTEL Collector в кластере)
const traceExporter = new OTLPTraceExporter({
  url:
    process.env.OTEL_EXPORTER_OTLP_ENDPOINT ||
    "http://otel-collector.monitoring.svc.cluster.local:4317",
});

const metricExporter = new OTLPMetricExporter({
  url:
    process.env.OTEL_EXPORTER_OTLP_ENDPOINT ||
    "http://otel-collector.monitoring.svc.cluster.local:4317",
});

// 3. Инициализация SDK
const sdk = new NodeSDK({
  resource,
  traceExporter,
  metricReader: new PeriodicExportingMetricReader({
    exporter: metricExporter,
    exportIntervalMillis: 15000, // Экспорт метрик каждые 15 секунд
  }),
  instrumentations: [
    new HttpInstrumentation({
      // Игнорировать healthcheck эндпоинты, чтобы не засорять трейсы
      ignoreIncomingRequestHook: (request) => {
        return request.url?.includes("/health") || false;
      },
    }),
    new NestInstrumentation(),
  ],
});

// 4. Запуск и обработка сигналов завершения
sdk.start();

process.on("SIGTERM", () => {
  sdk
    .shutdown()
    .then(() => console.log("Tracing terminated"))
    .catch((error) => console.log("Error terminating tracing", error))
    .finally(() => process.exit(0));
});

export default sdk;
