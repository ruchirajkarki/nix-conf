#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
ns=$(cat NAMESPACE)
img=$(kubectl get deployment web -n "$ns" -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null) || fail "Deployment web is gone"
[ "$img" = nginx:1.27-alpine ] || fail "web still runs '$img'"
rev=$(kubectl get deployment web -n "$ns" -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision}')
[ "${rev:-0}" -ge 3 ] || fail "Revision is $rev: it looks like web was recreated. Use kubectl rollout undo so history is kept."
kubectl rollout status deployment/web -n "$ns" --timeout=120s >/dev/null 2>&1 || fail "The rollback hasn't finished rolling out yet"
pass "Rolled back with history intact (now revision $rev), 2/2 ready."
