#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > "$LAB_WORKDIR/client.json" <<'JSON'
{
  "connect_timeout_ms": 0,
  "request_timeout_ms": 0,
  "retry": {
    "strategy": "fixed",
    "jitter": false,
    "max_attempts": 50
  },
  "circuit_breaker": {
    "enabled": false
  },
  "bulkhead": {
    "max_concurrent": 0
  }
}
JSON
