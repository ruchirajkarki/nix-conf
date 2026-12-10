#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
out=$(actionlint 2>&1) || fail "actionlint reports:
$out"
yq -o=json '.' .github/workflows/deploy.yml > "$LAB_ROOT/.wf.json" 2>/dev/null || fail ".github/workflows/deploy.yml is not valid YAML"
python3 - "$LAB_ROOT/.wf.json" 2>"$LAB_ROOT/.err" <<'PY' || fail "$(tail -1 "$LAB_ROOT/.err" | sed 's/^AssertionError: //')"
import json, sys, re
w = json.load(open(sys.argv[1]))
assert w.get("permissions") == {"contents": "read"}, "top-level permissions should be exactly contents: read"
d = w["jobs"]["deploy"]
p = d.get("permissions") or {}
assert p.get("id-token") == "write", "the deploy job needs permissions id-token: write for OIDC"
assert p.get("contents") == "read", "keep contents: read on the deploy job (job permissions replace the top-level ones)"
aws = [s for s in d["steps"] if "configure-aws-credentials" in str(s.get("uses", ""))]
assert aws, "keep the configure-aws-credentials step"
ref = aws[0]["uses"].split("@", 1)[1]
assert ref == "dc15517bef6b1d2dbba9c6871a971c61ecfbc08e", "pin configure-aws-credentials to the full SHA dc15517b... (got @%s)" % ref
wi = aws[0].get("with", {})
assert "aws-access-key-id" not in wi and "aws-secret-access-key" not in wi, "remove the long-lived access keys"
assert wi.get("role-to-assume") == "arn:aws:iam::123456789012:role/deploy", "use role-to-assume: arn:aws:iam::123456789012:role/deploy"
assert d.get("environment") == "production", "keep the production environment gate"
PY
pass "Least-privilege token, OIDC instead of keys, and a SHA-pinned action."
