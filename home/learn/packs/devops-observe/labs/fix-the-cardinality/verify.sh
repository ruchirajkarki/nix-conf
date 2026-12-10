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
      - series: 'http_requests_total{status="200",user_id="u1",instance="a"}'
        values: '0+60x10'
      - series: 'http_requests_total{status="200",user_id="u2",instance="b"}'
        values: '0+120x10'
      - series: 'http_requests_total{status="500",user_id="u3",instance="a"}'
        values: '0+30x10'
    promql_expr_test:
      - expr: status:http_requests:rate5m
        eval_time: 8m
        exp_samples:
          - labels: 'status:http_requests:rate5m{status="200"}'
            value: 3
          - labels: 'status:http_requests:rate5m{status="500"}'
            value: 0.5
T
out=$(promtool test rules "$LAB_ROOT/.tests.yml" 2>&1) || fail "Your rules don't behave as required:
$(echo "$out" | grep -v '^Unit Testing' | head -20)"
pass "One series per status: 200 -> 3 req/s, 500 -> 0.5 req/s. No user_id."
