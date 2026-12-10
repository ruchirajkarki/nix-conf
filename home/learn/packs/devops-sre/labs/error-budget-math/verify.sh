#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f answers.json ] || fail "answers.json is missing"
python3 - <<'EOF'
import json, math, sys

try:
    d = json.load(open("answers.json"))
except Exception as e:
    print(f"Invalid JSON: {e}")
    sys.exit(1)

if not math.isclose(float(d.get("budget_minutes_30d", 0)), 43.2, rel_tol=1e-3):
    print(f"budget_minutes_30d should be 43.2 (0.1% of 43,200 min), got {d.get('budget_minutes_30d')}")
    sys.exit(1)
if int(d.get("allowed_failed_requests", 0)) != 10000:
    print(f"allowed_failed_requests should be 10000 (0.1% of 10,000,000), got {d.get('allowed_failed_requests')}")
    sys.exit(1)
if not math.isclose(float(d.get("fast_burn_error_ratio", 0)), 0.0144, rel_tol=1e-3):
    print(f"fast_burn_error_ratio should be 0.0144 (14.4 * 0.001), got {d.get('fast_burn_error_ratio')}")
    sys.exit(1)
if d.get("policy_when_exhausted") != "freeze":
    print("policy_when_exhausted should be 'freeze' (pause risky feature launches and fix reliability)")
    sys.exit(1)

print("SLO error budget & burn-rate math verified!")
EOF
