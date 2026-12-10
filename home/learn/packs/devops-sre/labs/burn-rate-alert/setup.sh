#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > "$LAB_WORKDIR/burn-rate.yml" <<'YAML'
groups:
  - name: slo-burn-rate
    rules:
      - alert: HighErrorBudgetBurn
        expr: error_ratio_5m > 0.001
        labels:
          severity: warning
        annotations:
          summary: "Fast error budget burn"
YAML
