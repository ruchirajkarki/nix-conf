# Incidents and blameless postmortems

When production breaks, discipline beats heroics.

## Mitigate first, root-cause later

Your #1 job during an active outage is **restoring service** (minimizing MTTR), not proving why a race condition occurred:

1. Capture quick evidence (error logs, metrics link, recent deploy SHA).
2. Mitigate: roll back the last deploy, flip a kill-switch feature flag, failover, or shed load.
3. Investigate the deep root cause once customers are green.

## Incident roles

For SEV1/SEV2 incidents, split three roles explicitly:

- **Incident Commander (IC)**: owns decisions, keeps timeline/severity clear, does **not** SSH in or debug.
- **Ops Lead**: executes diagnostics and mitigation with engineers.
- **Comms Lead**: posts regular updates to stakeholders and the status page.

## Blameless postmortems

"Human error" is never a root cause — it is a **symptom** of a system that made a mistake too easy. A useful postmortem includes:

1. **Impact**: duration, affected users/requests, error budget spent.
2. **Timeline**: UTC timestamps of detection, mitigation, and resolution.
3. **Systemic causes**: missing guardrails, unclear alerts, untested failover.
4. **Action items**: concrete engineering fixes, each with a single **owner** and **due date**.
