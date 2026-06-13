# OPA Gatekeeper Policies

Этот каталог содержит политики Admission Controller (на языке Rego), которые обеспечивают соблюдение стандартов безопасности и эксплуатации в кластере Kubernetes.

## 📂 Структура политик

- `allowed-repos.rego`: Разрешает загрузку образов только из корпоративного ECR или `docker.io/library/`.
- `required-labels.rego`: Требует наличия меток `app.kubernetes.io/name`, `part-of` и `environment`.
- `resource-limits.rego`: Обязывает указывать `requests` и `limits` для CPU и Memory.
- `allowed-images.rego`: Запрещает использование тега `latest` или образов без тега.

## 🚀 Применение политик

Для применения этих политик в кластере с установленным OPA Gatekeeper:

1. Создайте `ConstraintTemplate` для каждой политики:

   ```bash
   kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/master/demo/basic/templates/k8srequiredlabels_template.yaml
   # (В реальном проекте шаблоны создаются на основе этих .rego файлов)
   ```
