{{- /*
Services, one per container with service.enabled:
  <fullname>-<container>            regular Service
  <fullname>-<container>-headless   headless Service (StatefulSet only)
  <fullname>                        governing headless Service (StatefulSet only)
All of them select the workload pods through the selector labels.
*/ -}}
{{- $fullName := include "chart.fullname" . -}}
{{- $labels := include "chart.labels" . -}}
{{- $selectorLabels := include "chart.selectorLabels" . -}}

{{- range $containers := .Values.containers }}
{{- if and $containers.service ( $containers.service.enabled | default false ) }}
---
apiVersion: v1
kind: Service
metadata:
  name: {{ (list $fullName $containers.name | join "-" | trunc 63 | trimSuffix "-") }}
  labels:
    {{- $labels | nindent 4 }}
  {{- with $containers.service.annotations }}
  annotations:
    {{- toYaml . | nindent 4 }}
  {{- end }}
spec:
  type: {{ $containers.service.type | default "ClusterIP" }}
  {{- with $containers.service.loadBalancerIP }}
  loadBalancerIP: {{ . }}
  {{- end }}
  {{- with $containers.service.externalTrafficPolicy }}
  externalTrafficPolicy: {{ . }}
  {{- end }}
  ports:
    {{- range $ports := $containers.service.ports }}
    - port: {{ $ports.port }}
      targetPort: {{ $ports.targetPort | default $ports.port }}
      protocol: {{ $ports.protocol | default "TCP" }}
      {{- with $ports.name }}
      name: {{ . }}
      {{- end }}
      {{- with $ports.nodePort }}
      nodePort: {{ . }}
      {{- end }}
    {{- end }}
  selector:
    {{- $selectorLabels | nindent 4 }}
{{- end }}
{{- end }}

{{- if eq .Values.kind "StatefulSet" }}
---
{{- /* Governing Service: its name must match the StatefulSet's serviceName so pods get stable DNS names */}}
apiVersion: v1
kind: Service
metadata:
  name: {{ $fullName }}
  labels:
    {{- $labels | nindent 4 }}
spec:
  clusterIP: None
  selector:
    {{- $selectorLabels | nindent 4 }}
{{- range $containers := .Values.containers }}
{{- if and $containers.service ( $containers.service.enabled | default false ) }}
---
apiVersion: v1
kind: Service
metadata:
  name: {{ (list $fullName $containers.name "headless" | join "-" | trunc 63 | trimSuffix "-") }}
  labels:
    {{- $labels | nindent 4 }}
  {{- with $containers.service.annotations }}
  annotations:
    {{- toYaml . | nindent 4 }}
  {{- end }}
spec:
  clusterIP: None
  ports:
    {{- range $ports := $containers.service.ports }}
    - port: {{ $ports.port }}
      targetPort: {{ $ports.targetPort | default $ports.port }}
      protocol: {{ $ports.protocol | default "TCP" }}
      {{- with $ports.name }}
      name: {{ . }}
      {{- end }}
    {{- end }}
  selector:
    {{- $selectorLabels | nindent 4 }}
{{- end }}
{{- end }}
{{- end }}
