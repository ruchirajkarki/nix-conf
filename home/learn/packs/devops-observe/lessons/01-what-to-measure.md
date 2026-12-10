# What to measure

You can't fix what you can't see. Production will fail in ways nobody predicted, and the only way to
find out what happened is the **telemetry** your systems emitted.

## Monitoring vs observability

- **Monitoring** answers questions you asked in advance: "Is the error rate above 5%?" Dashboards
  and alerts.
- **Observability** lets you ask *new* questions after the fact: "Why are only Android users in
  Nepal on v1.8 slow?" That needs rich, high-detail telemetry.

## Three kinds of telemetry

| | Metrics | Logs | Traces |
|---|---|---|---|
| What | numbers over time | timestamped events | one request's path through services |
| Cost | cheap, aggregated | medium to expensive | sampled |
| Answers | *that* something is wrong, and when | *what* happened in detail | *where* the time or error is |
| Tools | Prometheus, Grafana | Loki, Elasticsearch/OpenSearch | Tempo, Jaeger, via OpenTelemetry |

The usual investigation: a metric alert fires, you find a slow **trace**, then read the **logs** for
that trace ID.

## Checklists so you don't forget anything

**The four golden signals** (Google SRE), for any user-facing service:

1. **Latency**: how long requests take (track failed requests' latency separately).
2. **Traffic**: requests per second.
3. **Errors**: the rate of failed requests.
4. **Saturation**: how "full" the service is: CPU, memory, queue depth, connection pool.

**RED** (per service): **R**ate, **E**rrors, **D**uration. Same idea, easier to remember.

**USE** (per resource such as CPU, disk or network): **U**tilization, **S**aturation, **E**rrors.

## Metric types (Prometheus)

| Type | Behaviour | Example | Query with |
|---|---|---|---|
| Counter | only goes up | `http_requests_total` | `rate()` |
| Gauge | up and down | `queue_length` | directly |
| Histogram | counts per bucket | `http_request_duration_seconds_bucket{le="0.5"}` | `histogram_quantile()` |

## Labels and the cardinality trap

`http_requests_total{method="GET", route="/api/items", status="200"}`: every unique combination of
label values is its own **time series**. Labels like `status` (about 5 values) are fine. Labels like
`user_id`, `email` or the raw URL create millions of series and take Prometheus down. Use bounded
values only: route *templates* (`/items/:id`), not real paths.

---

**Drill:** the Concepts, Metrics and Methods categories.
**Next:** Prometheus and PromQL.
