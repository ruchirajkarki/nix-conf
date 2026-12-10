#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
yq -o=json -I=0 '.' app.yaml | python3 -c 'import sys,json; print(json.dumps([json.loads(l) for l in sys.stdin if l.strip()]))' > "$LAB_ROOT/.y.json" 2>"$LAB_ROOT/.yerr" || fail "Could not read the YAML: $(head -3 "$LAB_ROOT/.yerr")"
python3 - "$LAB_ROOT/.y.json" 2>"$LAB_ROOT/.err" <<'PY' || fail "$(tail -1 "$LAB_ROOT/.err" | sed 's/^AssertionError: //')"
import json, sys
docs = json.load(open(sys.argv[1]))
docs = docs if isinstance(docs, list) else [docs]
def find(kind, name=None):
    for d in docs:
        if d and d.get('kind') == kind and (name is None or d['metadata']['name'] == name):
            return d
    raise AssertionError('no %s%s found' % (kind, ' named ' + name if name else ''))
dep = find("Deployment", "shop-web")
assert dep["spec"]["template"]["metadata"]["labels"] == {"app": "shop-web", "tier": "frontend"}, "leave the Deployment as it was"
svc = find("Service", "shop-web")
sel = svc["spec"].get("selector", {})
labels = dep["spec"]["template"]["metadata"]["labels"]
assert sel and all(labels.get(k) == v for k, v in sel.items()), "the Service selector %s doesn't match the pod labels %s" % (sel, labels)
p = svc["spec"]["ports"][0]
assert p.get("port") == 80, "keep the Service port at 80"
assert p.get("targetPort") in (8080, "8080", "http"), "targetPort should be the container's port (8080 or the name http)"
PY
pass "The Service now selects the shop-web pods and targets port 8080."
