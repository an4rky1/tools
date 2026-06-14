# Infrastructure Tests

Тестирование инфраструктурного кода на всех уровнях.

## Структура

```
tests/
├── terraform/           # Terratest (Go) — тестирование Terraform-модулей
│   ├── go.mod
│   ├── go.sum
│   ├── vpc_test.go      # Тест VPC-модуля
│   └── eks_test.go      # Тест EKS-модуля
├── kubernetes/          # Conftest — валидация Helm и манифестов
│   ├── conftest_helm.yaml    # OPA/Rego политики для Helm
│   └── policy_test.sh        # Скрипт запуска conftest
├── security/            # OPA — Unit-тесты Rego-политик
│   ├── allowed_repos_test.rego
│   ├── required_labels_test.rego
│   ├── resource_limits_test.rego
│   └── opa_test.sh
└── integration/         # Интеграционные тесты (LocalStack)
    └── localstack_test.sh
```

## Запуск

```bash
# Conftest (Helm-манифесты)
cd tests/kubernetes && ./policy_test.sh

# OPA (Rego-политики)
cd tests/security && ./opa_test.sh

# LocalStack (интеграционные)
cd tests/integration && ./localstack_test.sh

# Terratest (Go — требует AWS credentials)
cd tests/terraform && go test -v -timeout 30m
```

## CI-интеграция

Все тесты запускаются в `.github/workflows/ci.yml`:
- `terraform validate` + `checkov` — на каждый PR
- `conftest` на каждый PR
- `opa test` на каждый PR
- `terratest` на merge в main/staging
