#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f shop-app.yaml ] || fail "Create shop-app.yaml"
yq -o=json '.' shop-app.yaml > "$LAB_ROOT/.a.json" 2>/dev/null || fail "Not valid YAML"
python3 - "$LAB_ROOT/.a.json" 2>"$LAB_ROOT/.err" <<'PY' || fail "$(tail -1 "$LAB_ROOT/.err" | sed 's/^AssertionError: //')"
import json, sys
a = json.load(open(sys.argv[1]))
assert a.get("apiVersion") == "argoproj.io/v1alpha1" and a.get("kind") == "Application", "apiVersion argoproj.io/v1alpha1, kind Application"
assert a["metadata"].get("name") == "shop" and a["metadata"].get("namespace") == "argocd", "metadata: name shop, namespace argocd"
s = a["spec"]
assert s.get("project") == "default", "spec.project: default"
src = s.get("source", {})
assert src.get("repoURL") == "https://git.example.com/shop/deploy.git", "source.repoURL is wrong"
assert src.get("path") == "overlays/prod" and src.get("targetRevision") == "main", "source.path overlays/prod and targetRevision main"
d = s.get("destination", {})
assert d.get("server") == "https://kubernetes.default.svc" and d.get("namespace") == "shop", "destination: server https://kubernetes.default.svc, namespace shop"
au = (s.get("syncPolicy") or {}).get("automated") or {}
assert au.get("prune") is True and au.get("selfHeal") is True, "syncPolicy.automated needs prune: true and selfHeal: true"
assert "CreateNamespace=true" in (s["syncPolicy"].get("syncOptions") or []), "add syncOptions: [CreateNamespace=true]"
PY
pass "A complete Application: automated sync with prune and self-heal."
