#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir -p work/base
cat > work/base/deployment.yaml <<'Y'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 1
  selector:
    matchLabels: { app: web }
  template:
    metadata:
      labels: { app: web }
    spec:
      containers:
        - name: web
          image: nginx:1.27-alpine
Y
cat > work/base/service.yaml <<'Y'
apiVersion: v1
kind: Service
metadata:
  name: web
spec:
  selector: { app: web }
  ports:
    - port: 80
Y
printf 'resources:\n  - deployment.yaml\n  - service.yaml\n' > work/base/kustomization.yaml
