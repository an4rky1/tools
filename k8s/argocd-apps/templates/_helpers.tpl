{{/*
============================================================================
HELPER FUNCTIONS: ArgoCD Apps
ОПИСАНИЕ: Переиспользуемые шаблоны для именования ресурсов ArgoCD
ВЕРСИЯ: 1.0.0
============================================================================
*/}}

{{/*
Создание имени проекта ArgoCD
*/}}
{{- define "argocd-apps.projectName" -}}
{{- default "nestjs-microservices" .Values.project.name }}
{{- end }}

{{/*
Создание имени корневого приложения (App of Apps)
*/}}
{{- define "argocd-apps.rootAppName" -}}
{{- printf "%s-root-app" (include "argocd-apps.projectName" .) }}
{{- end }}

{{/*
Создание имени приложения на основе элемента списка
*/}}
{{- define "argocd-apps.appName" -}}
{{- printf "%s-%s" (include "argocd-apps.projectName" $) .name }}
{{- end }}
