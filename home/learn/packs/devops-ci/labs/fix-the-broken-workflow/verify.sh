#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
out=$(actionlint 2>&1) || fail "actionlint reports:
$out"
yq -o=json '.' .github/workflows/deploy.yml > "$LAB_ROOT/.wf.json" 2>/dev/null || fail ".github/workflows/deploy.yml is not valid YAML"
python3 - "$LAB_ROOT/.wf.json" 2>"$LAB_ROOT/.err" <<'PY' || fail "$(tail -1 "$LAB_ROOT/.err" | sed 's/^AssertionError: //')"
import json, sys, re
w = json.load(open(sys.argv[1]))
j = w["jobs"]
assert set(j) >= {"build", "deploy"}, "keep both jobs: build and deploy"
needs = j["deploy"].get("needs")
assert needs == "build" or needs == ["build"], "deploy should need build"
assert j["build"]["runs-on"] == "ubuntu-latest", "build runs-on should be ubuntu-latest"
assert any("make build" in str(s.get("run", "")) for s in j["build"]["steps"]), "build should still run make build"
assert any("github.sha" in str(s.get("run", "")) for s in j["deploy"]["steps"]), "deploy should still print github.sha"
PY
pass "actionlint is clean and the intent is intact."
