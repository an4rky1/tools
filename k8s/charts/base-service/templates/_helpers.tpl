{{/*
============================================================================
HELPER FUNCTIONS: Base Service
ОПИСАНИЕ: Переиспользуемые шаблоны для именования ресурсов и меток
ВЕРСИЯ: 1.0.0
============================================================================
*/}}

{{/*
Создание имени чарта и версии
*/}}
{{- define "base-service.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Создание полностью квалифицированного имени приложения
*/}}
{{- define "base-service.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Создание имени Service Account
*/}}
{{- define "base-service.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "base-service.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Стандартные метки для всех ресурсов
*/}}
{{- define "base-service.labels" -}}
helm.sh/chart: {{ include "base-service.name" . }}-{{ .Chart.Version | replace "+" "_" }}
{{ include "base-service.selectorLabels" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/part-of: {{ .Values.global.projectName }}
app.kubernetes.io/environment: {{ .Values.global.environment }}
{{- end }}

{{/*
Селекторные метки для связывания ресурсов
*/}}
{{- define "base-service.selectorLabels" -}}
app.kubernetes.io/name: {{ include "base-service.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}
