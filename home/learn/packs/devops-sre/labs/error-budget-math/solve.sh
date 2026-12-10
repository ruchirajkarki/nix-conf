#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > answers.json <<'JSON'
{
  "budget_minutes_30d": 43.2,
  "allowed_failed_requests": 10000,
  "fast_burn_error_ratio": 0.0144,
  "policy_when_exhausted": "freeze"
}
JSON
