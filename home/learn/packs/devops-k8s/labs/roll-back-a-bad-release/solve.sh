#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
kubectl rollout undo deployment/web -n "$(cat NAMESPACE)" >/dev/null
kubectl rollout status deployment/web -n "$(cat NAMESPACE)" --timeout=180s >/dev/null
