#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
cat > work/rules.yml <<'Y'
groups:
  - name: traffic
    rules:
      - record: status:http_requests:rate5m
        expr: sum by (status, user_id) (rate(http_requests_total[5m]))
Y
