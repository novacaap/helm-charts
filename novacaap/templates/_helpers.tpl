{{/*
Application name: nameOverride, else the chart name. Used for the app.kubernetes.io/name label.
*/}}
{{- define "chart.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create the name used for the chart's resources.
Order of precedence: fullnameOverride, then nameOverride, then the release name.
This is a generic chart, so the chart name is deliberately not appended to the release name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "chart.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- default .Release.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}

{{/*
Chart name and version for the helm.sh/chart label.
*/}}
{{- define "chart.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
Use values labels.name and labels.version when set; otherwise use chart name and Chart.AppVersion.
*/}}
{{- define "chart.labels" -}}
helm.sh/chart: {{ include "chart.chart" . }}
{{ include "chart.selectorLabels" . }}
{{- $customLabels := default (dict) .Values.labels }}
{{- $version := default .Chart.AppVersion (get $customLabels "version") }}
{{- if $version }}
app.kubernetes.io/version: {{ $version | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
Use values labels.name when set; otherwise use chart name.
*/}}
{{- define "chart.selectorLabels" -}}
{{- $customLabels := default (dict) .Values.labels }}
app.kubernetes.io/name: {{ default (include "chart.name" .) (get $customLabels "name") }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
ServiceAccount name: serviceAccount.name, else the resource name when the chart creates it,
else "default".
*/}}
{{- define "chart.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "chart.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Image reference for a container. Pass the container's "image" map.
Uses repository@digest when image.digest is set, otherwise repository:tag (tag defaults to "latest").
*/}}
{{- define "chart.image" -}}
{{- if .digest -}}
{{- printf "%s@%s" .repository .digest -}}
{{- else -}}
{{- printf "%s:%s" .repository (toString (default "latest" .tag)) -}}
{{- end -}}
{{- end }}

{{/*
Image pull policy for a container. Pass the container's "image" map.
When image.pullPolicy is not set it follows the Kubernetes default:
Always for a missing or "latest" tag, IfNotPresent for a pinned tag or digest.
*/}}
{{- define "chart.imagePullPolicy" -}}
{{- if .pullPolicy -}}
{{- .pullPolicy -}}
{{- else if or .digest (and .tag (ne (toString .tag) "latest")) -}}
IfNotPresent
{{- else -}}
Always
{{- end -}}
{{- end }}
