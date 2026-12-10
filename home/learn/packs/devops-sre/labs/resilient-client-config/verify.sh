#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f client.json ] || fail "client.json is missing"
python3 - <<'EOF'
import json, sys

try:
    c = json.load(open("client.json"))
except Exception as e:
    print(f"Invalid JSON: {e}")
    sys.exit(1)

ct = c.get("connect_timeout_ms", 0)
rt = c.get("request_timeout_ms", 0)
if not (100 <= ct <= 2000):
    print(f"connect_timeout_ms must be 100..2000, got {ct}")
    sys.exit(1)
if not (ct < rt <= 10000):
    print(f"request_timeout_ms must be > connect_timeout_ms ({ct}) and <= 10000, got {rt}")
    sys.exit(1)

r = c.get("retry", {})
if r.get("strategy") != "exponential":
    print(f"retry.strategy must be 'exponential', got {r.get('strategy')!r}")
    sys.exit(1)
if r.get("jitter") is not True:
    print("retry.jitter must be true to prevent thundering herds")
    sys.exit(1)
if not (2 <= int(r.get("max_attempts", 0)) <= 5):
    print(f"retry.max_attempts must be 2..5, got {r.get('max_attempts')}")
    sys.exit(1)

if c.get("circuit_breaker", {}).get("enabled") is not True:
    print("circuit_breaker.enabled must be true")
    sys.exit(1)

mc = int(c.get("bulkhead", {}).get("max_concurrent", 0))
if not (1 <= mc <= 100):
    print(f"bulkhead.max_concurrent must be 1..100, got {mc}")
    sys.exit(1)

print("Resilient HTTP client config verified: bounded timeouts, exponential+jitter, circuit breaker, bulkhead!")
EOF
