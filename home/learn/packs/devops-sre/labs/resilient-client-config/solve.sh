#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > client.json <<'JSON'
{
  "connect_timeout_ms": 500,
  "request_timeout_ms": 2500,
  "retry": {
    "strategy": "exponential",
    "jitter": true,
    "max_attempts": 3
  },
  "circuit_breaker": {
    "enabled": true
  },
  "bulkhead": {
    "max_concurrent": 25
  }
}
JSON
