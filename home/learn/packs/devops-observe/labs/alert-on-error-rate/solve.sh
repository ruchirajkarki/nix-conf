#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > rules.yml <<'Y'
groups:
  - name: web
    rules:
      - alert: HighErrorRate
        expr: sum(rate(http_requests_total{status=~"5.."}[5m])) / sum(rate(http_requests_total[5m])) > 0.05
        for: 5m
        labels:
          severity: page
        annotations:
          summary: More than 5% of requests are failing
Y
