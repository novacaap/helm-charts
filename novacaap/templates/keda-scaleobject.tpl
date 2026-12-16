{{- /*
KEDA ScaledObject for the Deployment. Rendered when scaledObject.enabled is true.
Requires the KEDA CRDs in the cluster.
*/ -}}
{{- $fullName := include "chart.fullname" . -}}
{{- $labels := include "chart.labels" . -}}
{{- if .Values.scaledObject.enabled  }}
apiVersion: keda.sh/v1alpha1
kind: ScaledObject
metadata:
  name: {{ $fullName }}
  labels:
    {{- $labels | nindent 4 }}
spec:
  scaleTargetRef:
    name: {{ $fullName }}
    kind: {{ .Values.kind | default "Deployment" }}
    apiVersion: apps/v1
  {{- if .Values.scaledObject.pollingInterval }}
  pollingInterval: {{ .Values.scaledObject.pollingInterval }}
  {{- end }}
  {{- if .Values.scaledObject.cooldownPeriod }}
  cooldownPeriod: {{ .Values.scaledObject.cooldownPeriod }}
  {{- end }}
  {{- /* Checked for "unset" rather than truthiness so that 0 is rendered */}}
  {{- if not (kindIs "invalid" .Values.scaledObject.idleReplicaCount) }}
  idleReplicaCount: {{ .Values.scaledObject.idleReplicaCount }}
  {{- end }}
  minReplicaCount:  {{ ternary 1 .Values.scaledObject.minReplicaCount (kindIs "invalid" .Values.scaledObject.minReplicaCount) }}
  maxReplicaCount:  {{ .Values.scaledObject.maxReplicaCount | default "10" }}
  {{- with .Values.scaledObject.fallback }}
  fallback:
  {{- toYaml . | nindent 4 }}
  {{- end }}
  {{- with .Values.scaledObject.triggers }}
  triggers:
  {{- toYaml . | nindent 4 }}
  {{- end }}
  {{- with .Values.scaledObject.advanced }}
  advanced:
  {{- toYaml . | nindent 4 }}
  {{- end }}
{{- end }}
