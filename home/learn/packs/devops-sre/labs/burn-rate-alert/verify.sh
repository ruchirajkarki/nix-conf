#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f burn-rate.yml ] || fail "burn-rate.yml is missing"
promtool check rules burn-rate.yml >/dev/null 2>&1 || fail "promtool check rules failed on burn-rate.yml"

cat > "$LAB_ROOT/.burn-test.yml" <<'YAML'
rule_files:
  - burn-rate.yml
evaluation_interval: 1m
tests:
  - interval: 1m
    input_series:
      - series: 'error_ratio_5m{service="api"}'
        values: '0.02 0.02 0.02'
      - series: 'error_ratio_1h{service="api"}'
        values: '0.02 0.02 0.02'
      - series: 'error_ratio_5m{service="blip"}'
        values: '0.02 0.02 0.02'
      - series: 'error_ratio_1h{service="blip"}'
        values: '0.005 0.005 0.005'
      - series: 'error_ratio_5m{service="healthy"}'
        values: '0.002 0.002 0.002'
      - series: 'error_ratio_1h{service="healthy"}'
        values: '0.002 0.002 0.002'
    alert_rule_test:
      - eval_time: 2m
        alertname: HighErrorBudgetBurn
        exp_alerts:
          - exp_labels:
              service: api
              severity: page
            exp_annotations:
              summary: "Fast error budget burn"
YAML

if out=$(promtool test rules "$LAB_ROOT/.burn-test.yml" 2>&1); then
  pass "Multi-window burn-rate alert passes promtool unit tests (pages on sustained burn, ignores 5m blips)!"
else
  fail "promtool test rules failed:
$out"
fi
