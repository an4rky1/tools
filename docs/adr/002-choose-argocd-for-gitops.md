# ADR-002: GitOps через ArgoCD

## Статус
Accepted

## Контекст
Необходимо автоматизировать доставку приложений в Kubernetes.
Рассматривались:
- **ArgoCD** — Pull-based GitOps, де-факто стандарт
- **Flux v2** — Альтернатива, тоже pull-based
- **Spinnaker** — Push-based, тяжеловесный

Ключевые требования:
- Git как source of truth
- Multi-cluster support (prod + DR)
- SSO/SAML интеграция
- Web UI с наглядным состоянием приложений
- App of Apps для управления зависимостями

## Решение
Используем **ArgoCD** с App of Apps паттерном.

## Последствия
- Pull-based — кластер сам тянет желаемое состояние из Git
- Auto-sync + self-heal — инфраструктура восстанавливается автоматически
- ArgoCD Image Updater для автоматического обновления образов
- Сложнее onboarding — нужно понимать App of Apps
