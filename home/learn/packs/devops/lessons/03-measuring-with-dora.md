# Measuring DevOps: the DORA metrics

DORA (DevOps Research and Assessment) is a research programme, now part of Google Cloud. It has run
the *State of DevOps* survey across tens of thousands of teams since 2014. Its key finding:
**speed and stability are not a trade-off.** The best teams deploy more often *and* break things
less. As of 2026-01 (dora.dev), DORA tracks **five** software delivery metrics:

## Throughput: how fast changes flow

| Metric | Question it answers |
|---|---|
| **Change lead time** | How long from commit to running in production? |
| **Deployment frequency** | How often do we deploy to production? |
| **Failed deployment recovery time** | When a deploy breaks production, how fast do we recover? (formerly "MTTR") |

## Instability: how often changes hurt

| Metric | Question it answers |
|---|---|
| **Change fail rate** | What share of deploys need an immediate fix or rollback? |
| **Deployment rework rate** | What share of deploys are unplanned fixes for user-facing bugs? |

## Why these five work together

- Deploying often with a high change fail rate means you're moving fast and breaking things.
- A low fail rate from deploying twice a year means you're safe but slow, and each deploy is huge and scary.
- Small, frequent deploys tend to fix both, because each change is easy to test, review and roll back.

## How you'll use them in this track

- **CI/CD (stage 6)** improves lead time and deployment frequency.
- **Safe deployment strategies (stage 6) and observability (stage 10)** improve recovery time and change fail rate.
- **SRE (stage 13)** adds SLOs: reliability targets from the *user's* point of view, which decide when to slow down.

## A worked example

Last month a team made 40 deploys. 2 were rolled back, and 6 were hotfixes. Median lead time was 3 hours. Recovery took 8 minutes.

- Deployment frequency: 40 / month (about 2 per working day)
- Change fail rate: 2 / 40 = **5%**
- Deployment rework rate: 6 / 40 = **15%**. That is high, so look at test coverage for the areas being hotfixed.

---

**Drill:** `learn devops drill` (the DORA metrics category).
**Next stage:** `learn devops-linux read 1`.
