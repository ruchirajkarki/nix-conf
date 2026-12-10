# Alerts that matter, logs and traces

## Alerting rules

```yaml
groups:
  - name: web-alerts
    rules:
      - alert: HighErrorRate
        expr: |
          sum(rate(http_requests_total{status=~"5.."}[5m]))
            / sum(rate(http_requests_total[5m])) > 0.05
        for: 5m                       # must be true for 5 straight minutes
        labels:
          severity: page
        annotations:
          summary: "More than 5% of requests are failing"
          runbook: "https://wiki/runbooks/high-error-rate"
```

- **`for:`** stops one blip from paging anyone. The alert goes *pending*, then *firing*.
- **Alertmanager** groups, deduplicates, silences and routes alerts (Slack, email, PagerDuty).
- **Test your alerts.** `promtool test rules` feeds synthetic series to your rules and checks when
  they fire. Run it in CI. An alert that never fires when it should is worse than no alert.

## Alert on symptoms

Page a human only when **users are hurting**: errors, latency, availability. Causes (high CPU, a
nearly full disk) belong on dashboards or in a ticket queue. "CPU 95%" while users are happy isn't
an emergency. Pages that don't matter train people to ignore pages. That's **alert fatigue**, and it
causes outages.

Every page should be **urgent, actionable and real**, and link a runbook.

## Logs: structured, centralised

```json
{"ts":"2026-12-10T09:14:03Z","level":"error","service":"payments","msg":"charge failed","order_id":4211,"trace_id":"4bf92f35..."}
```

- **Structured (JSON)** logs can be filtered by field. Free text can only be grepped.
- **Centralise** them (Loki, OpenSearch). A crashed pod's local logs are gone with the pod.
- Locally, `jq` reads JSON logs: `jq -r 'select(.level=="error") | .service' app.log | sort | uniq -c`.
- Never log secrets, tokens or personal data.

## Traces and OpenTelemetry

A **trace** follows one request through every service. It's a tree of **spans**, each a timed
operation (an HTTP call, a DB query). The trace ID travels in the `traceparent` header, and
including it in logs ties all three signals together.

**OpenTelemetry (OTel)** is the vendor-neutral standard: SDKs for every language plus a Collector
that receives metrics, logs and traces and forwards them anywhere (Prometheus, Tempo, Loki, or a
vendor). Instrument once, and change backends without touching code.

---

**Drill:** the Alerting, Logs and Traces categories.
**Labs:** `alert-on-error-rate`, `errors-per-service`.
