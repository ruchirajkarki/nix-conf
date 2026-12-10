#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f .github/workflows/ci.yml ] || fail "Create .github/workflows/ci.yml"
out=$(actionlint 2>&1) || fail "actionlint reports:
$out"
yq -o=json '.' .github/workflows/ci.yml > "$LAB_ROOT/.wf.json" 2>/dev/null || fail ".github/workflows/ci.yml is not valid YAML"
python3 - "$LAB_ROOT/.wf.json" 2>"$LAB_ROOT/.err" <<'PY' || fail "$(tail -1 "$LAB_ROOT/.err" | sed 's/^AssertionError: //')"
import json, sys, re
w = json.load(open(sys.argv[1]))
on = w.get("on") or w.get(True)
assert isinstance(on, dict), "on: should list push and pull_request"
assert "main" in (on.get("push") or {}).get("branches", []), "trigger on push to branches: [main]"
assert "pull_request" in on, "also trigger on pull_request"
job = w.get("jobs", {}).get("test")
assert job, "need a job named test"
assert job.get("runs-on") == "ubuntu-latest", "test should run on ubuntu-latest"
steps = job.get("steps", [])
assert any(str(s.get("uses", "")).startswith("actions/checkout@") for s in steps), "check out the code with actions/checkout"
assert any("make test" in str(s.get("run", "")) for s in steps), "add a step that runs make test"
PY
pass "ci.yml triggers on push to main and PRs, checks out, runs make test, and lints clean."
