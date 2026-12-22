{{/*
Expand the name of the chart.
*/}}
{{- define "common.names.name" -}}
{{- if .Values.nameOverride }}
{{- .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- "app" }}
{{- end }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "common.names.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default "" .Values.nameOverride }}
{{- if $name }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- else }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "common.labels.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "common.labels.standard" -}}
helm.sh/chart: {{ include "common.labels.chart" . }}
{{ include "common.labels.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "common.labels.selectorLabels" -}}
app.kubernetes.io/name: {{ include "common.names.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "common.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "common.names.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Create a short app name based on the image repository
*/}}
{{- define "common.names.appName" -}}
{{- if .Values.image.repository }}
{{- $repo := .Values.image.repository }}
{{- $tagParts := split ":" $repo }}
{{- $repo = "" }}
{{- range $tagParts }}
{{- if not $repo }}
{{- $repo = . }}
{{- end }}
{{- end }}
{{- $parts := split "/" $repo }}
{{- $lastPart := "" }}
{{- range $parts }}
{{- $lastPart = . }}
{{- end }}
{{- $lastPart | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- "app" }}
{{- end }}
{{- end }}

{{/*
Main container name. A container name must be a DNS-1123 label (lowercase
letters, digits and "-", at most 63 characters, starting and ending with a
letter or digit), but image names may contain "." and "_" (llama.cpp,
my_app). Every run of other characters becomes "-", so such images install
instead of failing validation. Names that were already valid are unchanged,
so existing releases keep their pod template.
*/}}
{{- define "common.names.containerName" -}}
{{- $name := regexReplaceAll "[^a-z0-9-]+" (include "common.names.appName" . | lower) "-" | trunc 63 | trimAll "-" }}
{{- default "app" $name }}
{{- end }}

{{/*
Deployment name. fullnameOverride wins, so one value names every object in the
release. Otherwise it is <release>-<last segment of image.repository>, kept as
the default so existing releases keep their Deployment names.
*/}}
{{- define "common.names.deploymentName" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else if .Values.image.repository }}
{{- $appName := include "common.names.appName" . }}
{{- printf "%s-%s" .Release.Name $appName | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- include "common.names.fullname" . }}
{{- end }}
{{- end }}
