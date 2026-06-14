# ADR-003: Service Mesh — Istio с mTLS STRICT

## Статус
Accepted

## Контекст
Микросервисная архитектура требует:
- Шифрования трафика между сервисами (mTLS)
- Канареечных деплоев и A/B тестирования
- Детальной observability (traces, metrics, logs)
- Authorization Policies (Zero Trust)

Рассматривались:
- **Istio** — самый функциональный, де-факто стандарт
- **Linkerd** — легче, но меньше возможностей
- **Cilium** — на основе eBPF, интересно, но менее зрелое для service mesh

## Решение
Используем **Istio** в режиме `mTLS STRICT` с Authorization Policies.

## Последствия
- Полная изоляция сервисов — по умолчанию весь трафик запрещён
- Istio Ingress Gateway заменяет ALB для внутренней маршрутизации
- Envoy sidecar добавляет ~10ms latency и требует ресурсов (CPU/Memory overhead)
- Сложность — операционка Istio требует отдельной экспертизы
