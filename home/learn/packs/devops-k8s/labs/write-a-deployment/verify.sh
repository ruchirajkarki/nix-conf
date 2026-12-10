#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f deployment.yaml ] || fail "Create deployment.yaml"
yq -o=json -I=0 '.' deployment.yaml | python3 -c 'import sys,json; print(json.dumps([json.loads(l) for l in sys.stdin if l.strip()]))' > "$LAB_ROOT/.y.json" 2>"$LAB_ROOT/.yerr" || fail "Could not read the YAML: $(head -3 "$LAB_ROOT/.yerr")"
python3 - "$LAB_ROOT/.y.json" 2>"$LAB_ROOT/.err" <<'PY' || fail "$(tail -1 "$LAB_ROOT/.err" | sed 's/^AssertionError: //')"
import json, sys
docs = json.load(open(sys.argv[1]))
docs = docs if isinstance(docs, list) else [docs]
def find(kind, name=None):
    for d in docs:
        if d and d.get('kind') == kind and (name is None or d['metadata']['name'] == name):
            return d
    raise AssertionError('no %s%s found' % (kind, ' named ' + name if name else ''))
d = find("Deployment", "web")
s = d["spec"]
assert s.get("replicas") == 3, "replicas should be 3"
assert s["selector"]["matchLabels"].get("app") == "web", "selector.matchLabels should be app: web"
assert s["template"]["metadata"]["labels"].get("app") == "web", "pod template labels need app: web"
cs = [c for c in s["template"]["spec"]["containers"] if c["name"] == "web"]
assert cs, "need a container named web"
c = cs[0]
assert c["image"] == "nginx:1.27-alpine", "image should be nginx:1.27-alpine"
assert any(p.get("containerPort") == 80 for p in c.get("ports", [])), "add containerPort: 80"
r = c.get("resources", {})
assert str(r.get("requests", {}).get("cpu")) == "100m" and str(r.get("requests", {}).get("memory")) == "64Mi", "requests should be cpu: 100m, memory: 64Mi"
assert str(r.get("limits", {}).get("memory")) == "128Mi", "limits.memory should be 128Mi"
rp = c.get("readinessProbe", {}).get("httpGet", {})
assert rp.get("path") == "/" and rp.get("port") in (80, "80"), "readinessProbe should httpGet path / port 80"
PY
pass "A well-formed Deployment: replicas, labels, resources and a readiness probe."
