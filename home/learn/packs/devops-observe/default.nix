# DevOps track, stage 10: observability (metrics, logs, traces, alerting).
# Sources (as of 2026-12): Prometheus docs https://prometheus.io/docs/ (metric types, PromQL,
# histograms and summaries, alerting rules, unit testing rules with promtool), Google SRE book
# "Monitoring Distributed Systems" (four golden signals) https://sre.google/sre-book/monitoring-distributed-systems/ ,
# RED method (Tom Wilkie), USE method https://www.brendangregg.com/usemethod.html ,
# OpenTelemetry docs https://opentelemetry.io/docs/
{
  pkgs,
  tomlPack,
  ...
}:
tomlPack ./. {
  sharedLib = ../_shared/devops-lib.sh;
  # promtool lives in the `cli` output of the prometheus package.
  labInputs = with pkgs; [prometheus.cli jq python3];
}
