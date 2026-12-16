{{- /*
CronJob. Rendered when kind is "CronJob".
The pod spec is kept in step with deployment.tpl, statefulset.tpl and job.tpl.
*/ -}}
{{- $fullName := include "chart.fullname" . -}}
{{- $labels := include "chart.labels" . -}}
{{- $selectorLabels := include "chart.selectorLabels" . -}}
{{- $shareVolume := .Values.shareVolume -}}
{{- if eq .Values.kind "CronJob" }}
apiVersion: batch/v1
kind: CronJob
metadata:
  name: {{ $fullName }}
  labels:
    {{- $labels | nindent 4 }}
    {{- /* labels.name and labels.version only feed the app.kubernetes.io labels above */}}
    {{- with (omit (default (dict) .Values.labels) "name" "version") }}
      {{- toYaml . | nindent 4 }}
    {{- end }}
  {{- with .Values.annotations }}
  annotations:
    {{- toYaml . | nindent 4 }}
  {{- end }}
spec:
  schedule: "{{ .Values.schedule }}"
  {{- with .Values.startingDeadlineSeconds }}
  startingDeadlineSeconds: {{ . }}
  {{- end }}
  successfulJobsHistoryLimit: {{ .Values.successfulJobsHistoryLimit }}
  failedJobsHistoryLimit: {{ .Values.failedJobsHistoryLimit }}
  concurrencyPolicy: {{ .Values.concurrencyPolicy }}
  suspend: {{ .Values.suspend }}
  timeZone: {{ .Values.timeZone }}
  jobTemplate:
    spec:
      backoffLimit: {{ .Values.backoffLimit }}
      parallelism: {{ ternary 1 .Values.parallelism (kindIs "invalid" .Values.parallelism) }}
      completions: {{ .Values.completions | default 1 }}
      completionMode: {{ .Values.completionMode | default "NonIndexed" }}
      {{- with .Values.activeDeadlineSeconds }}
      activeDeadlineSeconds: {{ . }}
      {{- end }}
      {{- with .Values.ttlSecondsAfterFinished }}
      ttlSecondsAfterFinished: {{ . }}
      {{- end }}
      {{- with .Values.podFailurePolicy }}
      podFailurePolicy:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      template:
        metadata:
          {{- with .Values.podAnnotations }}
          annotations:
            {{- toYaml . | nindent 12 }}
          {{- end }}
          {{- /* Selector labels let the Service, NetworkPolicy and PDB match these pods */}}
          labels:
            {{- $selectorLabels | nindent 12 }}
            {{- with .Values.podLabels }}
            {{- toYaml . | nindent 12 }}
            {{- end }}
        spec:
          {{- with .Values.imagePullSecrets }}
          imagePullSecrets:
            {{- toYaml . | nindent 12 }}
          {{- end }}
          serviceAccountName: {{ include "chart.serviceAccountName" . }}
          {{- /* Both default to true; compared as strings so an explicit false is respected */}}
          automountServiceAccountToken: {{ ne (toString .Values.serviceAccount.automount) "false" }}
          enableServiceLinks: {{ ne (toString .Values.enableServiceLinks) "false" }}
          {{- with .Values.podSecurityContext }}
          securityContext:
            {{- toYaml . | nindent 12 }}
          {{- end }}
          {{- with .Values.terminationGracePeriodSeconds }}
          terminationGracePeriodSeconds: {{ . }}
          {{- end }}
          dnsPolicy: {{ .Values.dnsPolicy | default "ClusterFirst" }}
          {{- with .Values.dnsConfig }}
          dnsConfig:
            {{- toYaml . | nindent 12 }}
          {{- end }}
          {{- with .Values.runtimeClassName }}
          runtimeClassName: {{ . }}
          {{- end }}
          {{- with .Values.priorityClassName }}
          priorityClassName: {{ . }}
          {{- end }}
          {{- with .Values.schedulerName }}
          schedulerName: {{ . }}
          {{- end }}
          {{- with .Values.readinessGates }}
          readinessGates:
            {{- toYaml . | nindent 12 }}
          {{- end }}
          {{- if .Values.shareProcessNamespace }}
          shareProcessNamespace: true
          {{- end }}
          {{- /* restartPolicy: Always turns an init container into a native sidecar */}}
          {{- if ( .Values.initcontainers | default false ) }}
          initContainers:
            {{- range $init := .Values.initcontainers }}
            - name: {{ $init.name }}
              {{- with $init.securityContext }}
              securityContext:
                {{- toYaml . | nindent 16 }}
              {{- end }}
              image: {{ include "chart.image" $init.image | quote }}
              imagePullPolicy: {{ include "chart.imagePullPolicy" $init.image }}
              {{- with $init.workingDir }}
              workingDir: {{ . }}
              {{- end }}
              {{- with $init.image.command }}
              command:
              {{- toYaml . | nindent 16 }}
              {{- end }}
              {{- with $init.image.args }}
              args:
              {{- toYaml . | nindent 16 }}
              {{- end }}
              {{- with $init.env }}
              env:
                {{- toYaml . | nindent 16 }}
              {{- end }}
              {{- /* User envFrom entries, plus the chart ConfigMap/Secret when the container opts in */}}
              {{- if or $init.envFrom $init.configEnv $init.secretEnv }}
              envFrom:
              {{- if $init.envFrom }}
                {{- toYaml $init.envFrom | nindent 16 }}
              {{- end }}
              {{- if $init.configEnv }}
                - configMapRef:
                    name: {{ $fullName }}-config-env
              {{- end }}
              {{- if $init.secretEnv }}
                - secretRef:
                    name: {{ $fullName }}-secret-env
              {{- end }}
              {{- end }}
              {{- with $init.resources }}
              resources:
                {{- toYaml . | nindent 16 }}
              {{- end }}
              {{- with $init.restartPolicy }}
              restartPolicy: {{ . }}
              {{- end }}
              {{- with $init.livenessProbe }}
              livenessProbe:
                {{- toYaml . | nindent 16 }}
              {{- end }}
              {{- with $init.readinessProbe }}
              readinessProbe:
                {{- toYaml . | nindent 16 }}
              {{- end }}
              {{- with $init.startupProbe }}
              startupProbe:
                {{- toYaml . | nindent 16 }}
              {{- end }}
              terminationMessagePolicy: {{ $init.terminationMessagePolicy | default "File" }}
              terminationMessagePath: {{ $init.terminationMessagePath | default "/dev/termination-log" }}
              {{- if $init.stdin }}
              stdin: true
              {{- end }}
              {{- if $init.tty }}
              tty: true
              {{- end }}
              volumeMounts:
                {{- if $shareVolume }}
                - name: sharevolume
                  mountPath: {{ $shareVolume }}
                {{- end }}
              {{- with $init.volumeMounts }}
                {{- toYaml . | nindent 16 }}
              {{- end }}
            {{- end }}
          {{- end }}
          containers:
            {{- range $containers := .Values.containers }}
            - name: {{ $containers.name }}
              {{- with $containers.securityContext }}
              securityContext:
                {{- toYaml . | nindent 16 }}
              {{- end }}
              image: {{ include "chart.image" $containers.image | quote }}
              imagePullPolicy: {{ include "chart.imagePullPolicy" $containers.image }}
              {{- with $containers.workingDir }}
              workingDir: {{ . }}
              {{- end }}
              {{- with $containers.image.command }}
              command:
              {{- toYaml . | nindent 16 }}
              {{- end }}
              {{- with $containers.image.args }}
              args:
              {{- toYaml . | nindent 16 }}
              {{- end }}
              {{- with $containers.env }}
              env:
                {{- toYaml . | nindent 16 }}
              {{- end }}
              {{- /* User envFrom entries, plus the chart ConfigMap/Secret when the container opts in */}}
              {{- if or $containers.envFrom $containers.configEnv $containers.secretEnv }}
              envFrom:
              {{- if $containers.envFrom }}
                {{- toYaml $containers.envFrom | nindent 16 }}
              {{- end }}
              {{- if $containers.configEnv }}
                - configMapRef:
                    name: {{ $fullName }}-config-env
              {{- end }}
              {{- if $containers.secretEnv }}
                - secretRef:
                    name: {{ $fullName }}-secret-env
              {{- end }}
              {{- end }}
              {{- with $containers.resources }}
              resources:
                {{- toYaml . | nindent 16 }}
              {{- end }}
              {{- with $containers.resizePolicy }}
              resizePolicy:
                {{- toYaml . | nindent 16 }}
              {{- end }}
              {{- /* Container ports mirror the ports of the container's Service */}}
              {{- if and $containers.service ( $containers.service.enabled | default false ) }}
              ports:
                {{- range $port := $containers.service.ports }}
                - name: {{ $port.name }}
                  containerPort: {{ $port.targetPort | default $port.port }}
                  protocol: {{ $port.protocol | default "TCP" }}
                {{- end }}
              {{- end }}
              {{- with $containers.livenessProbe }}
              livenessProbe:
                {{- toYaml . | nindent 16 }}
              {{- end }}
              {{- with $containers.readinessProbe }}
              readinessProbe:
                {{- toYaml . | nindent 16 }}
              {{- end }}
              {{- with $containers.startupProbe }}
              startupProbe:
                {{- toYaml . | nindent 16 }}
              {{- end }}
              {{- with $containers.lifecycle }}
              lifecycle:
                {{- toYaml . | nindent 16 }}
              {{- end }}
              terminationMessagePolicy: {{ $containers.terminationMessagePolicy | default "File" }}
              terminationMessagePath: {{ $containers.terminationMessagePath | default "/dev/termination-log" }}
              {{- if $containers.stdin }}
              stdin: true
              {{- end }}
              {{- if $containers.tty }}
              tty: true
              {{- end }}
              volumeMounts:
                {{- if $shareVolume }}
                - name: sharevolume
                  mountPath: {{ $shareVolume }}
                {{- end }}
              {{- with $containers.volumeMounts }}
                {{- toYaml . | nindent 16 }}
              {{- end }}
            {{- end }}
          volumes:
            {{- /* Shared emptyDir mounted in every container; disabled when shareVolume is empty */}}
            {{- if $shareVolume }}
            - name: sharevolume
              {{- if .Values.shareVolumeSizeLimit }}
              emptyDir:
                sizeLimit: {{ .Values.shareVolumeSizeLimit }}
              {{- else }}
              emptyDir: {}
              {{- end }}
            {{- end }}
          {{- with .Values.volumes }}
          {{- toYaml . | nindent 12 }}
          {{- end }}
          {{- /* Chart ConfigMaps as volumes; mount them with containers[].volumeMounts */}}
          {{- if .Values.configEnv.enabled }}
            - name: config-env
              configMap:
                name:  {{ $fullName }}-config-env
          {{- end }}
          {{- if .Values.configMap.enabled }}
            - name: config-map
              configMap:
                name:  {{ $fullName }}-config-file
          {{- end }}
          {{- with .Values.nodeSelector }}
          nodeSelector:
            {{- toYaml . | nindent 12 }}
          {{- end }}
          {{- with .Values.affinity }}
          affinity:
            {{- toYaml . | nindent 12 }}
          {{- end }}
          {{- with .Values.topologySpreadConstraints }}
          topologySpreadConstraints:
            {{- toYaml . | nindent 12 }}
          {{- end }}
          {{- with .Values.tolerations }}
          tolerations:
            {{- toYaml . | nindent 12 }}
          {{- end }}
          {{- with .Values.hostAliases }}
          hostAliases:
            {{- toYaml . | nindent 12 }}
          {{- end }}
          restartPolicy: {{ .Values.restartPolicy | default "OnFailure" }}
{{- end }}