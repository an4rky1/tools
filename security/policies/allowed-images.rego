# ============================================================================
# ПОЛИТИКА: Allowed Images (No Latest Tag)
# ОПИСАНИЕ: Запрещает использование тега 'latest' или отсутствие тега у образа
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Воспроизводимость развертываний (Reproducibility) и безопасность
# ============================================================================
package k8sallowedimages

violation[{"msg": msg}] {
  container := input.review.object.spec.containers[_]
  endswith(container.image, ":latest")
  msg := sprintf("Контейнер '%v' использует тег 'latest', что запрещено. Укажите конкретную версию или digest.", [container.name])
}

violation[{"msg": msg}] {
  container := input.review.object.spec.containers[_]
  not contains(container.image, ":")
  not contains(container.image, "@")
  msg := sprintf("Контейнер '%v' не имеет явно указанного тега или digest образа.", [container.name])
}
