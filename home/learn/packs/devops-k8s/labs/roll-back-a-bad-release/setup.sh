#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
echo "$LAB_PREFIX" > work/NAMESPACE
kubectl create namespace "$LAB_PREFIX" >/dev/null
web_deployment() {  # web_deployment IMAGE: apply Deployment web (container web, 2 replicas)
  kubectl apply -n "$LAB_PREFIX" -f - >/dev/null <<Y
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 2
  selector:
    matchLabels: { app: web }
  template:
    metadata:
      labels: { app: web }
    spec:
      containers:
        - name: web
          image: $1
          ports:
            - containerPort: 80
Y
}
web_deployment nginx:1.27-alpine
kubectl rollout status deployment/web -n "$LAB_PREFIX" --timeout=180s >/dev/null
kubectl set image deployment/web web=nginx:1.27-alpine-broken -n "$LAB_PREFIX" >/dev/null
