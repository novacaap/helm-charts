{{- /*
Redirect Ingress per container with ingressRedirect.enabled.
AWS Load Balancer Controller only: the "ssl-redirect" backend refers to an action
defined in the Ingress annotations, not to a real Service.
*/ -}}
{{- $fullName := include "chart.fullname" . -}}
{{- $labels := include "chart.labels" . -}}
{{- $selectorLabels := include "chart.selectorLabels" . -}}
{{- range $containers := .Values.containers }}
{{- if and $containers.ingressRedirect ( $containers.ingressRedirect.enabled | default false) }}
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: {{ (list $fullName $containers.name "redirect" | join "-" | trunc 63 | trimSuffix "-") }}
  labels:
    {{- $labels | nindent 4 }}
  {{- with $containers.ingressRedirect.annotations }}
  annotations:
    {{- toYaml . | nindent 4 }}
  {{- end }}
spec:
  {{- if $containers.ingressRedirect.className }}
  ingressClassName: {{ $containers.ingressRedirect.className }}
  {{- end }}
  {{- if $containers.ingressRedirect.tls }}
  tls:
    {{- range $containers.ingressRedirect.tls }}
    - hosts:
        {{- range .hosts }}
        - {{ . | quote }}
        {{- end }}
      secretName: {{ .secretName }}
    {{- end }}
  {{- end }}
  rules:
    {{- range $containers.ingressRedirect.hosts }}
    - host: {{ .host | quote }}
      http:
        paths:
          {{- range .paths }}
          - path: {{ .path | quote }}
            pathType: {{ .pathType | default "Prefix" }}
            backend:
              service:
                name: ssl-redirect
                port:
                  name: use-annotation
          {{- end }}
    {{- end }}
{{- end }}
{{- end }}