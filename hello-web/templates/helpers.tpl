{{/* Nom du chart */}}
{{- define "hello-web.name" -}}
{{- .Chart.Name | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Nom complet des ressources.
Si le nom de la release contient déjà le nom du chart, on ne le répète pas.
  helm install demo      → demo-hello-web
  helm install hello-web → hello-web
*/}}
{{- define "hello-web.fullname" -}}
{{- if contains .Chart.Name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name .Chart.Name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}

{{/* "hello-web-0.1.0" */}}
{{- define "hello-web.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/* Labels de sélection : STABLES, utilisés par le selector (immuable) */}}
{{- define "hello-web.selectorLabels" -}}
app.kubernetes.io/name: {{ include "hello-web.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/* Labels standard complets, posés sur toutes les ressources */}}
{{- define "hello-web.labels" -}}
helm.sh/chart: {{ include "hello-web.chart" . }}
{{ include "hello-web.selectorLabels" . }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/* Tag d'image : values.image.tag, sinon appVersion. "latest" est refusé. */}}
{{- define "hello-web.imageTag" -}}
{{- $tag := .Values.image.tag | default .Chart.AppVersion | toString }}
{{- if eq $tag "latest" }}
{{- fail "image.tag ne doit pas être 'latest' : utilisez un tag figé (ex. 0.4)" }}
{{- end }}
{{- $tag }}
{{- end }}