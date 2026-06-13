# ============================================================================
# ПОЛИТИКА: Allowed Repositories
# ОПИСАНИЕ: Запрещает использование образов из неразрешенных реестров
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Supply Chain Security (разрешен только корпоративный ECR и официальные образы)
# ============================================================================
package k8sallowedrepos

violation[{"msg": msg}] {
  container := input.review.object.spec.containers[_]
  satisfied := [good | repo = container.image; good = startswith(repo, "123456789012.dkr.ecr.us-east-1.amazonaws.com/") or startswith(repo, "docker.io/library/")]
  not all(satisfied)
  msg := sprintf("Контейнер '%v' использует неразрешенный репозиторий образов: '%v'. Разрешены только ECR и docker.io/library/", [container.name, container.image])
}

violation[{"msg": msg}] {
  container := input.review.object.spec.initContainers[_]
  satisfied := [good | repo = container.image; good = startswith(repo, "123456789012.dkr.ecr.us-east-1.amazonaws.com/") or startswith(repo, "docker.io/library/")]
  not all(satisfied)
  msg := sprintf("Init-контейнер '%v' использует неразрешенный репозиторий образов: '%v'", [container.name, container.image])
}
