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
      - series: 'http_request_duration_seconds_bucket{job="web",instance="a",le="0.1"}'
        values: '0+1500x15'
      - series: 'http_request_duration_seconds_bucket{job="web",instance="b",le="0.1"}'
        values: '0+1500x15'
      - series: 'http_request_duration_seconds_bucket{job="web",instance="a",le="0.5"}'
        values: '0+2700x15'
      - series: 'http_request_duration_seconds_bucket{job="web",instance="b",le="0.5"}'
        values: '0+2700x15'
      - series: 'http_request_duration_seconds_bucket{job="web",instance="a",le="1"}'
        values: '0+3000x15'
      - series: 'http_request_duration_seconds_bucket{job="web",instance="b",le="1"}'
        values: '0+3000x15'
      - series: 'http_request_duration_seconds_bucket{job="web",instance="a",le="+Inf"}'
        values: '0+3000x15'
      - series: 'http_request_duration_seconds_bucket{job="web",instance="b",le="+Inf"}'
        values: '0+3000x15'
    promql_expr_test:
      - expr: round(job:http_request_duration_seconds:p95 * 100)
        eval_time: 10m
        exp_samples:
          - labels: '{job="web"}'
            value: 75
T
out=$(promtool test rules "$LAB_ROOT/.tests.yml" 2>&1) || fail "Your rules don't behave as required:
$(echo "$out" | grep -v '^Unit Testing' | head -20)"
pass "p95 per job is recorded correctly (0.75s on the test data, across both instances)."
