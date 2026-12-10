# Prometheus and PromQL

## How Prometheus works

Prometheus **pulls** (scrapes) `/metrics` from every target every 15-30 s and stores the samples.
Apps expose their own metrics with a client library. **Exporters** expose metrics for things that
can't (node_exporter for the host, postgres_exporter, and so on).

```
# what /metrics looks like
http_requests_total{route="/api/items",status="200"} 10432
http_requests_total{route="/api/items",status="500"} 17
```

## PromQL, built up step by step

```promql
http_requests_total                                    # raw counters (always rising: useless alone)
rate(http_requests_total[5m])                          # per-second rate over 5 minutes, per series
sum(rate(http_requests_total[5m]))                     # total RPS across all instances
sum by (status) (rate(http_requests_total[5m]))        # RPS per status code
sum(rate(http_requests_total{status=~"5.."}[5m]))
  / sum(rate(http_requests_total[5m]))                 # error RATIO (0.02 = 2%)
```

- Always `rate()` a counter before aggregating, and aggregate with `sum by (...)` to choose which
  labels survive.
- `=~ "5.."` is a regex match: any status starting with 5.

## Latency percentiles from histograms

```promql
histogram_quantile(0.95,
  sum by (le) (rate(http_request_duration_seconds_bucket[5m])))
```

This means "95% of requests were faster than X seconds". Keep **`le`** in the `by (...)`, because
`histogram_quantile` needs the buckets. Use percentiles, not averages: an average of 100 ms can hide
1% of users waiting 10 s.

## Recording rules

Expensive queries used on many dashboards should be precomputed:

```yaml
groups:
  - name: web
    rules:
      - record: job:http_request_duration_seconds:p95
        expr: histogram_quantile(0.95, sum by (le, job) (rate(http_request_duration_seconds_bucket[5m])))
```

The naming convention `level:metric:operations` tells readers what a recorded series is.

---

**Drill:** the PromQL and Prometheus categories.
**Labs:** `p95-recording-rule`, `fix-the-cardinality`.
