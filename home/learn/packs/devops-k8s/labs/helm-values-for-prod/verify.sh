#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f prod-values.yaml ] || fail "Create prod-values.yaml"
sha_before=$(cat chart/values.yaml chart/templates/*.yaml | cksum)
helm template shop ./chart -f prod-values.yaml | yq -o=json -I=0 '.' - | python3 -c 'import sys,json; print(json.dumps([json.loads(l) for l in sys.stdin if l.strip()]))' > "$LAB_ROOT/.y.json" 2>"$LAB_ROOT/.yerr" || fail "Could not read the YAML: $(head -3 "$LAB_ROOT/.yerr")"
python3 - "$LAB_ROOT/.y.json" 2>"$LAB_ROOT/.err" <<'PY' || fail "$(tail -1 "$LAB_ROOT/.err" | sed 's/^AssertionError: //')"
import json, sys
docs = json.load(open(sys.argv[1]))
docs = docs if isinstance(docs, list) else [docs]
def find(kind, name=None):
    for d in docs:
        if d and d.get('kind') == kind and (name is None or d['metadata']['name'] == name):
            return d
    raise AssertionError('no %s%s found' % (kind, ' named ' + name if name else ''))
d = find("Deployment", "shop-web")
assert d["spec"]["replicas"] == 3, "replicas should be 3"
assert d["spec"]["template"]["spec"]["containers"][0]["image"] == "nginx:1.27.3-alpine", "image should be nginx:1.27.3-alpine"
s = find("Service", "shop-web")
assert s["spec"]["type"] == "ClusterIP", "service type should be ClusterIP"
assert s["spec"]["ports"][0]["port"] == 8080, "service port should be 8080"
PY
grep -q 'replicaCount: 1' chart/values.yaml || fail "Don't edit the chart; put overrides in prod-values.yaml"
pass "prod-values.yaml renders 3 replicas, the pinned image and a ClusterIP on 8080."
