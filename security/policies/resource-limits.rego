# ============================================================================
# ПОЛИТИКА: Resource Limits
# ОПИСАНИЕ: Требует указания requests и limits для CPU и Memory в каждом контейнере
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Предотвращение "noisy neighbor" проблем и гарантия стабильности кластера
# ============================================================================
package k8sresourcelimits

violation[{"msg": msg}] {
  container := input.review.object.spec.containers[_]
  not container.resources.requests.cpu
  msg := sprintf("Контейнер '%v' не имеет запроса (request) на CPU", [container.name])
}

violation[{"msg": msg}] {
  container := input.review.object.spec.containers[_]
  not container.resources.requests.memory
  msg := sprintf("Контейнер '%v' не имеет запроса (request) на память", [container.name])
}

violation[{"msg": msg}] {
  container := input.review.object.spec.containers[_]
  not container.resources.limits.cpu
  msg := sprintf("Контейнер '%v' не имеет лимита (limit) на CPU", [container.name])
}

violation[{"msg": msg}] {
  container := input.review.object.spec.containers[_]
  not container.resources.limits.memory
  msg := sprintf("Контейнер '%v' не имеет лимита (limit) на память", [container.name])
}
