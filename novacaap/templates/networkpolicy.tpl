{{- /*
NetworkPolicy for the workload pods. Rendered when networkPolicy.enabled is true.
"networkPolicy" is the supported values key; the old "NetworkPolicy" key is merged
on top of it so existing values files keep working.
*/ -}}
{{- $fullName := include "chart.fullname" . -}}
{{- $labels := include "chart.labels" . -}}
{{- $selectorLabels := include "chart.selectorLabels" . -}}
{{- $np := mergeOverwrite (dict) (deepCopy (default (dict) .Values.networkPolicy)) (deepCopy (default (dict) .Values.NetworkPolicy)) -}}
{{- if $np.enabled }}
kind: NetworkPolicy
apiVersion: networking.k8s.io/v1
metadata:
  name: {{ $fullName }}
  labels:
    {{- $labels | nindent 4 }}
  {{- with $np.annotations }}
  annotations:
    {{- toYaml . | nindent 4 }}
  {{- end }}
spec:
  podSelector:
    matchLabels:
      {{- $selectorLabels | nindent 6 }}
  {{- /* Explicit policyTypes win; otherwise they are derived from the rules */}}
  {{- if $np.policyTypes }}
  policyTypes:
    {{- toYaml $np.policyTypes | nindent 4 }}
  {{- else if or $np.ingressRules $np.egressRules }}
  policyTypes:
  {{- if $np.ingressRules }}
    - Ingress
  {{- end }}
  {{- if $np.egressRules }}
    - Egress
  {{- end }}
  {{- end }}

  {{- if $np.ingressRules }}
  ingress:
  {{-  range $rule := $np.ingressRules }}
    - from:
  {{- toYaml $rule.selectors | nindent 8 }}
      ports:
  {{- toYaml $rule.ports | nindent 8 }}  
  {{- end }}
  {{- end }}

  {{- if $np.egressRules }}
  egress:
  {{-  range $rule := $np.egressRules }}
    - to:
  {{- toYaml $rule.selectors | nindent 8 }}
      ports:
  {{- toYaml $rule.ports | nindent 8 }}  
  {{- end }}
  {{- end }}

{{- end }}