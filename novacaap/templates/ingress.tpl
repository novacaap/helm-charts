{{- /*
Ingress per container with ingress.enabled, routing to that container's Service
(<fullname>-<container>). validate.tpl ensures the Service is enabled.
*/ -}}
{{- $fullName := include "chart.fullname" . -}}
{{- $labels := include "chart.labels" . -}}
{{- $selectorLabels := include "chart.selectorLabels" . -}}
{{- range $containers := .Values.containers }}
{{- if and $containers.ingress ( $containers.ingress.enabled | default false) }}
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: {{ (list $fullName $containers.name | join "-" | trunc 63 | trimSuffix "-") }}
  labels:
    {{- $labels | nindent 4 }}
  {{- with $containers.ingress.annotations }}
  annotations:
    {{- toYaml . | nindent 4 }}
  {{- end }}
spec:
  {{- if $containers.ingress.className }}
  ingressClassName: {{ $containers.ingress.className }}
  {{- end }}
  {{- if $containers.ingress.tls }}
  tls:
    {{- range $containers.ingress.tls }}
    - hosts:
        {{- range .hosts }}
        - {{ . | quote }}
        {{- end }}
      secretName: {{ .secretName }}
    {{- end }}
  {{- end }}
  rules:
    {{- range $containers.ingress.hosts }}
    - host: {{ .host | quote }}
      http:
        paths:
          {{- range .paths }}
          - path: {{ .path | quote }}
            pathType: {{ .pathType | default "Prefix" }}
            backend:
              service:
                name: {{ (list $fullName $containers.name | join "-" | trunc 63 | trimSuffix "-") }}
                port:
                  {{- /* Backend port: explicit number, else explicit name, else the first Service port */}}
                  {{- $portNumber := dig "backend" "port" "number" "" . }}
                  {{- $portName := dig "backend" "port" "name" "" . }}
                  {{- if $portNumber }}
                  number: {{ $portNumber }}
                  {{- else if $portName }}
                  name: {{ $portName }}
                  {{- else }}
                  number: {{ (first $containers.service.ports).port }}
                  {{- end }}
          {{- end }}
    {{- end }}
{{- end }}
{{- end }}