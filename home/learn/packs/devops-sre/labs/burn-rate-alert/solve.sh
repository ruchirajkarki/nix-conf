#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > burn-rate.yml <<'YAML'
groups:
  - name: slo-burn-rate
    rules:
      - alert: HighErrorBudgetBurn
        expr: error_ratio_5m > 0.0144 and error_ratio_1h > 0.0144
        labels:
          severity: page
        annotations:
          summary: "Fast error budget burn"
YAML
