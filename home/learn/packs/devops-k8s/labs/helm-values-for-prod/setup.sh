#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir -p work/chart/templates
printf 'apiVersion: v2\nname: shop\nversion: 0.1.0\n' > work/chart/Chart.yaml
cat > work/chart/values.yaml <<'Y'
replicaCount: 1
image:
  repository: nginx
  tag: 1.27-alpine
service:
  type: NodePort
  port: 80
Y
cat > work/chart/templates/deployment.yaml <<'Y'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}-web
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels: { app: {{ .Release.Name }}-web }
  template:
    metadata:
      labels: { app: {{ .Release.Name }}-web }
    spec:
      containers:
        - name: web
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
Y
cat > work/chart/templates/service.yaml <<'Y'
apiVersion: v1
kind: Service
metadata:
  name: {{ .Release.Name }}-web
spec:
  type: {{ .Values.service.type }}
  selector: { app: {{ .Release.Name }}-web }
  ports:
    - port: {{ .Values.service.port }}
      targetPort: 80
Y
