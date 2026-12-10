#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > "$LAB_WORKDIR/answers.json" <<'JSON'
{
  "budget_minutes_30d": 0,
  "allowed_failed_requests": 0,
  "fast_burn_error_ratio": 0,
  "policy_when_exhausted": ""
}
JSON
