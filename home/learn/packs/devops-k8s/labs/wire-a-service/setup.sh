#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
cat > work/app.yaml <<'Y'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: shop-web
spec:
  replicas: 2
  selector:
    matchLabels: { app: shop-web, tier: frontend }
  template:
    metadata:
      labels: { app: shop-web, tier: frontend }
    spec:
      containers:
        - name: web
          image: nginx:1.27-alpine
          ports:
            - name: http
              containerPort: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: shop-web
spec:
  selector: { app: web }
  ports:
    - port: 80
      targetPort: 80
Y
