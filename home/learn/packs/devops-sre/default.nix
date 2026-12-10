# DevOps track, stage 13: SRE, reliability, incidents and designing for failure.
# Sources (as of 2026-12): Google SRE Book https://sre.google/sre-book/table-of-contents/ ,
# Google SRE Workbook (Alerting on SLOs / multi-window multi-burn-rate)
# https://sre.google/workbook/alerting-on-slos/ , AWS Builders' Library (Timeouts, retries,
# and backoff with jitter) https://aws.amazon.com/builders-library/timeouts-retries-and-backoff-with-jitter/ ,
# Principles of Chaos Engineering https://principlesofchaos.org/
{
  pkgs,
  tomlPack,
  ...
}:
tomlPack ./. {
  sharedLib = ../_shared/devops-lib.sh;
  labInputs = with pkgs; [prometheus.cli jq python3];
}
