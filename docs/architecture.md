# Архитектура системы NestJS Microservices

Этот документ описывает высокоуровневую и детальную архитектуру микросервисной платформы, развернутой в Amazon EKS.

## 1. Системный контекст (C4 Level 1)

Диаграмма показывает, как система взаимодействует с внешними пользователями и зависимыми системами.

```mermaid
flowchart TD
    User([👤 End User]) -->|HTTPS / WSS| ALB["🌐 AWS ALB / WAF"]
    Dev([👨‍💻 Developer]) -->|Git Push| GH["🐙 GitHub Repository"]
    GH -->|Webhook| GHA["⚙️ GitHub Actions CI/CD"]
    GHA -->|Deploy| EKS["☸️ Amazon EKS Cluster"]

    ALB -->|HTTP/gRPC| APIGW["🚪 API Gateway (NestJS)"]

    subgraph AWS Cloud [AWS Production Environment]
        EKS
        APIGW -->|HTTP| USVC["👤 User Service (NestJS)"]
        APIGW -->|HTTP| OSVC["📦 Order Service (NestJS)"]

        USVC -->|TCP 5432| RDS[("🗄️ RDS PostgreSQL")]
        USVC -->|TCP 6379| REDIS[("⚡ ElastiCache Redis")]
        OSVC -->|TCP 9098| MSK[("📨 MSK Kafka")]

        EKS -.->|Metrics| PROM["📊 Prometheus / Grafana"]
        EKS -.->|Logs| LOKI["📝 Loki"]
        EKS -.->|Traces| JAEGER["🔍 Jaeger"]
    end

    classDef aws fill:#FF9900,stroke:#333,stroke-width:2px,color:#fff;
    classDef k8s fill:#326CE5,stroke:#333,stroke-width:2px,color:#fff;
    classDef db fill:#336791,stroke:#333,stroke-width:2px,color:#fff;
    class ALB,RDS,REDIS,MSK,PROM,LOKI,JAEGER aws;
    class EKS,APIGW,USVC,OSVC k8s;
    class User,Dev,GH,GHA default;
```
