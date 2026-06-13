# Falco Runtime Security

Falco — это система обнаружения вторжений во время выполнения (Runtime Security) для Kubernetes, использующая системные вызовы (syscalls) для выявления аномального поведения.

## Особенности конфигурации

- **Движок**: Используется eBPF (`driver.kind: ebpf`), что безопаснее и не требует компиляции kernel-модулей при обновлении ядра узла.
- **Правила**: Дефолтные правила отключены (`defaultRules.create: false`) для снижения шума. Используются только кастомные правила, специфичные для NestJS.
- **Интеграция**: Включен `falcosidekick` для отправки алертов напрямую в Alertmanager.

## Установка

```bash
helm repo add falcosecurity https://falcosecurity.github.io/charts
helm repo update
helm install falco falcosecurity/falco -n monitoring -f security/kubernetes/falco/values.yaml
kubectl apply -f security/kubernetes/falco/rules/custom-rules.yaml
```
