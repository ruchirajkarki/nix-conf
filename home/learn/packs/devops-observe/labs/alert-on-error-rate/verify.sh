#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f rules.yml ] || fail "Create rules.yml"
out=$(promtool check rules rules.yml 2>&1) || fail "promtool check rules fails:
$out"
cat > "$LAB_ROOT/.tests.yml" <<T
rule_files:
  - $PWD/rules.yml
evaluation_interval: 1m
tests:
  - interval: 1m
    input_series:
      - series: 'http_requests_total{status="200",instance="a"}'
        values: '0+100x30'
      - series: 'http_requests_total{status="503",instance="a"}'
        values: '0+10x30'
    alert_rule_test:
      - eval_time: 3m
        alertname: HighErrorRate
        exp_alerts: []
      - eval_time: 15m
        alertname: HighErrorRate
        exp_alerts:
          - exp_labels: { severity: page }
            exp_annotations: { summary: "More than 5% of requests are failing" }
  - interval: 1m
    input_series:
      - series: 'http_requests_total{status="200",instance="a"}'
        values: '0+100x30'
      - series: 'http_requests_total{status="500",instance="a"}'
        values: '0+1x30'
    alert_rule_test:
      - eval_time: 20m
        alertname: HighErrorRate
        exp_alerts: []
T
out=$(promtool test rules "$LAB_ROOT/.tests.yml" 2>&1) || fail "Your rules don't behave as required:
$(echo "$out" | grep -v '^Unit Testing' | head -20)"
pass "HighErrorRate waits 5m, fires at 9% errors, stays quiet at 1%."
