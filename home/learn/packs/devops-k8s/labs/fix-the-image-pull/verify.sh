#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
ns=$(cat NAMESPACE)
img=$(kubectl get deployment web -n "$ns" -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null) || fail "Deployment web is gone - fix it, don't delete it"
[ "$img" = nginx:1.27-alpine ] || fail "The image is still '$img'. kubectl describe pod shows the pull error."
kubectl rollout status deployment/web -n "$ns" --timeout=120s >/dev/null 2>&1 || fail "web isn't fully rolled out yet: $(kubectl get pods -n "$ns" --no-headers 2>/dev/null | awk '{print $1, $3}' | tr '\n' ' ')"
[ "$(kubectl get deployment web -n "$ns" -o jsonpath='{.status.readyReplicas}')" = 2 ] || fail "Want 2 ready replicas"
pass "web runs nginx:1.27-alpine with 2/2 ready."
