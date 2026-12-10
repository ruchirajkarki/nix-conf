#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f overlays/prod/kustomization.yaml ] || fail "Create overlays/prod/kustomization.yaml"
kustomize build overlays/prod | yq -o=json -I=0 '.' - | python3 -c 'import sys,json; print(json.dumps([json.loads(l) for l in sys.stdin if l.strip()]))' > "$LAB_ROOT/.y.json" 2>"$LAB_ROOT/.yerr" || fail "Could not read the YAML: $(head -3 "$LAB_ROOT/.yerr")"
python3 - "$LAB_ROOT/.y.json" 2>"$LAB_ROOT/.err" <<'PY' || fail "$(tail -1 "$LAB_ROOT/.err" | sed 's/^AssertionError: //')"
import json, sys
docs = json.load(open(sys.argv[1]))
docs = docs if isinstance(docs, list) else [docs]
def find(kind, name=None):
    for d in docs:
        if d and d.get('kind') == kind and (name is None or d['metadata']['name'] == name):
            return d
    raise AssertionError('no %s%s found' % (kind, ' named ' + name if name else ''))
d = find("Deployment", "prod-web")
assert d["spec"]["replicas"] == 4, "prod should run 4 replicas (got %s)" % d["spec"]["replicas"]
assert d["spec"]["template"]["spec"]["containers"][0]["image"] == "nginx:1.27.3-alpine", "image should be nginx:1.27.3-alpine"
s = find("Service", "prod-web")
for o in (d, s):
    assert o["metadata"].get("labels", {}).get("env") == "prod", "%s needs label env: prod" % o["kind"]
PY
pass "kustomize build overlays/prod: prod-web, 4 replicas, pinned image, env=prod."
