{{- /*
Helm test: run with `helm test <release>`.
Checks that every TCP port of every enabled container Service accepts connections.
Nothing is rendered when tests are disabled or no Service is enabled (e.g. Job/CronJob).
*/ -}}
{{- $fullName := include "chart.fullname" . -}}
{{- $tests := default (dict) .Values.tests -}}
{{- $targets := list -}}
{{- range $c := .Values.containers -}}
{{- if and $c.service $c.service.enabled -}}
{{- $svc := list $fullName $c.name | join "-" | trunc 63 | trimSuffix "-" -}}
{{- range $p := $c.service.ports -}}
{{- if eq (default "TCP" $p.protocol) "TCP" -}}
{{- $targets = append $targets (printf "%s %d" $svc (int $p.port)) -}}
{{- end -}}
{{- end -}}
{{- end -}}
{{- end -}}
{{- if and (ne (toString $tests.enabled) "false") $targets }}
apiVersion: v1
kind: Pod
metadata:
  name: {{ printf "%s-test-connection" $fullName | trunc 63 | trimSuffix "-" }}
  labels:
    helm.sh/chart: {{ include "chart.chart" . }}
    app.kubernetes.io/instance: {{ .Release.Name }}
    app.kubernetes.io/managed-by: {{ .Release.Service }}
    app.kubernetes.io/component: test
  annotations:
    helm.sh/hook: test
    helm.sh/hook-delete-policy: before-hook-creation
spec:
  restartPolicy: Never
  automountServiceAccountToken: false
  {{- with .Values.imagePullSecrets }}
  imagePullSecrets:
    {{- toYaml . | nindent 4 }}
  {{- end }}
  {{- with .Values.nodeSelector }}
  nodeSelector:
    {{- toYaml . | nindent 4 }}
  {{- end }}
  {{- with .Values.tolerations }}
  tolerations:
    {{- toYaml . | nindent 4 }}
  {{- end }}
  securityContext:
    runAsNonRoot: true
    runAsUser: 65534
    runAsGroup: 65534
    seccompProfile:
      type: RuntimeDefault
  containers:
    - name: test-connection
      image: {{ include "chart.image" (default (dict "repository" "busybox" "tag" "1.36") $tests.image) | quote }}
      imagePullPolicy: {{ include "chart.imagePullPolicy" (default (dict "repository" "busybox" "tag" "1.36") $tests.image) }}
      securityContext:
        allowPrivilegeEscalation: false
        readOnlyRootFilesystem: true
        capabilities:
          drop:
            - ALL
      resources:
        requests:
          cpu: 10m
          memory: 16Mi
        limits:
          cpu: 100m
          memory: 32Mi
      command:
        - sh
        - -c
        - |
          check() {
            i=1
            until nc -z -w 5 "$1" "$2"; do
              if [ "$i" -ge {{ int (default 5 $tests.retries) }} ]; then
                echo "FAIL: $1:$2 is not reachable"
                exit 1
              fi
              i=$((i + 1))
              sleep 3
            done
            echo "OK: $1:$2"
          }
          {{- range $target := $targets }}
          check {{ $target }}
          {{- end }}
{{- end }}
