#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
out=$(actionlint 2>&1) || fail "actionlint reports:
$out"
yq -o=json '.' .github/workflows/ci.yml > "$LAB_ROOT/.wf.json" 2>/dev/null || fail ".github/workflows/ci.yml is not valid YAML"
python3 - "$LAB_ROOT/.wf.json" 2>"$LAB_ROOT/.err" <<'PY' || fail "$(tail -1 "$LAB_ROOT/.err" | sed 's/^AssertionError: //')"
import json, sys, re
w = json.load(open(sys.argv[1]))
job = w["jobs"]["test"]
m = (job.get("strategy") or {}).get("matrix") or {}
vals = [v for v in m.values() if isinstance(v, list)]
assert any(sorted(str(x) for x in v) == ["20", "22"] for v in vals), "add strategy.matrix with a list of [20, 22]"
key = [k for k, v in m.items() if isinstance(v, list) and sorted(str(x) for x in v) == ["20", "22"]][0]
setup = [s for s in job["steps"] if str(s.get("uses", "")).startswith("actions/setup-node@")]
assert setup, "keep the actions/setup-node step"
w_ = setup[0].get("with", {})
assert re.fullmatch(r"\$\{\{\s*matrix\." + re.escape(key) + r"\s*\}\}", str(w_.get("node-version", ""))), "node-version should be ${{ matrix.%s }}" % key
assert w_.get("cache") == "npm", "add cache: npm to setup-node"
PY
pass "test runs on Node 20 and 22 with the npm cache."
