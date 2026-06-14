# ============================================================================
# ФАЙЛ: allowed_repos_test.rego
# ОПИСАНИЕ: Unit-тесты для политики allowed-repos
# ВЕРСИЯ: 1.0.0
# ============================================================================

package kubernetes.admission

import data.allowed_repos

test_allowed_repo_allowed {
  allowed_repos.deny[_] == false with input as {
    "kind": "Pod",
    "spec": {
      "containers": [{"image": "123456789012.dkr.ecr.us-east-1.amazonaws.com/nestjs-app:1.0.0"}],
    },
  }
}

test_allowed_repo_denied {
  deny with input as {
    "kind": "Pod",
    "spec": {
      "containers": [{"image": "docker.io/unauthorized/image:latest"}],
    },
  }
}
