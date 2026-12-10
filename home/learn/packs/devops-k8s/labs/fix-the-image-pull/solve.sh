#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
kubectl set image deployment/web web=nginx:1.27-alpine -n "$(cat NAMESPACE)" >/dev/null
kubectl rollout status deployment/web -n "$(cat NAMESPACE)" --timeout=180s >/dev/null
