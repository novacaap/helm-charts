{{- /*
Values validation. Renders nothing; it stops the install/upgrade with a clear
message when the values are inconsistent.
*/ -}}
{{- /* Workload kind */}}
{{- $kind := required "values.kind is required and must be one of Deployment|StatefulSet|Job|CronJob" .Values.kind -}}
{{- if not (has $kind (list "Deployment" "StatefulSet" "Job" "CronJob")) -}}
{{- fail (printf "values.kind=%s is not supported; use one of Deployment|StatefulSet|Job|CronJob" $kind) -}}
{{- end -}}
{{- /* Autoscaling: Deployment only, and HPA and KEDA are mutually exclusive */}}
{{- if and .Values.autoscaling.enabled (ne $kind "Deployment") -}}
{{- fail "values.autoscaling.enabled=true is only supported when values.kind is Deployment" -}}
{{- end -}}
{{- if and .Values.scaledObject.enabled (ne $kind "Deployment") -}}
{{- fail "values.scaledObject.enabled=true is only supported when values.kind is Deployment" -}}
{{- end -}}
{{- if and .Values.autoscaling.enabled .Values.scaledObject.enabled -}}
{{- fail "values.autoscaling.enabled and values.scaledObject.enabled cannot both be true: KEDA creates its own HPA" -}}
{{- end -}}
{{- if and .Values.scaledObject.enabled (empty .Values.scaledObject.triggers) -}}
{{- fail "values.scaledObject.triggers must include at least one trigger when scaledObject.enabled=true" -}}
{{- end -}}
{{- /* Job and CronJob */}}
{{- if and (eq $kind "CronJob") (not .Values.schedule) -}}
{{- fail "values.schedule is required when values.kind is CronJob" -}}
{{- end -}}
{{- if and (has $kind (list "Job" "CronJob")) (eq (toString .Values.restartPolicy) "Always") -}}
{{- fail "values.restartPolicy must be OnFailure or Never when values.kind is Job or CronJob" -}}
{{- end -}}
{{- /* PodDisruptionBudget: exactly one of minAvailable or maxUnavailable */}}
{{- if .Values.podDisruptionBudget.enabled -}}
{{- $hasMin := not (kindIs "invalid" .Values.podDisruptionBudget.minAvailable) -}}
{{- $hasMax := not (kindIs "invalid" .Values.podDisruptionBudget.maxUnavailable) -}}
{{- if and $hasMin $hasMax -}}
{{- fail "values.podDisruptionBudget: set only one of minAvailable or maxUnavailable" -}}
{{- end -}}
{{- if not (or $hasMin $hasMax) -}}
{{- fail "values.podDisruptionBudget: set minAvailable or maxUnavailable when enabled=true" -}}
{{- end -}}
{{- end -}}
{{- /* Containers */}}
{{- if empty .Values.containers -}}
{{- fail "values.containers must include at least one container" -}}
{{- end -}}
{{- range $index, $container := .Values.containers -}}
{{- if not $container.name -}}
{{- fail (printf "values.containers[%d].name is required" $index) -}}
{{- end -}}
{{- if or (not $container.image) (not $container.image.repository) -}}
{{- fail (printf "values.containers[%d].image.repository is required" $index) -}}
{{- end -}}
{{- $serviceEnabled := and $container.service $container.service.enabled -}}
{{- if and $serviceEnabled (empty $container.service.ports) -}}
{{- fail (printf "values.containers[%d].service.ports must be set when service.enabled=true" $index) -}}
{{- end -}}
{{- if and $container.ingress $container.ingress.enabled (not $serviceEnabled) -}}
{{- fail (printf "values.containers[%d].ingress.enabled=true requires service.enabled=true with at least one port, because the Ingress routes to that Service" $index) -}}
{{- end -}}
{{- if and $container.secretEnv (not $.Values.secretEnv.enabled) -}}
{{- fail (printf "values.containers[%d].secretEnv=true requires values.secretEnv.enabled=true" $index) -}}
{{- end -}}
{{- end -}}
