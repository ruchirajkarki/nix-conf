#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > rules.yml <<'Y'
groups:
  - name: latency
    rules:
      - record: job:http_request_duration_seconds:p95
        expr: histogram_quantile(0.95, sum by (le, job) (rate(http_request_duration_seconds_bucket[5m])))
Y
