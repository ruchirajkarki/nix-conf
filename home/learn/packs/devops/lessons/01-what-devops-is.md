# What DevOps is (and isn't)

## The problem it solved

Before DevOps, most companies split software work in two:

- **Developers** wrote features and wanted to ship them fast.
- **Operations** ran the servers and wanted nothing to change, because change caused outages.

Code was "thrown over the wall" from dev to ops a few times a year. Each release was big, risky and
slow, and when it broke, each side blamed the other.

In 2009 Patrick Debois organised the first "DevOpsDays" in Ghent, and the word stuck. The idea:
**the same team builds and runs the software, and automation makes frequent small changes safe.**

## DevOps is not

- **A job title or a tool.** You can't buy DevOps. "DevOps engineer" usually means someone who
  builds the automation (CI/CD, infrastructure, monitoring) that lets everyone work this way.
- **Only Kubernetes.** Containers and clusters are tools. A team running one VM with a good
  pipeline can be more "DevOps" than a team with 50 clusters and manual deploys.

## CALMS: a quick health check

| Letter | Means | Looks like |
|---|---|---|
| **C**ulture | shared ownership, no blame | devs are on call for what they ship |
| **A**utomation | machines do repeatable work | build, test, deploy, infra are scripts |
| **L**ean | small batches, remove waste | small PRs, short-lived branches |
| **M**easurement | decide with data | DORA metrics, SLOs, dashboards |
| **S**haring | knowledge flows | runbooks, postmortems, docs in the repo |

## The Three Ways

From *The Phoenix Project* and *The DevOps Handbook*:

1. **Flow**: make work move fast from idea to production (small batches, automation, fewer handoffs).
2. **Feedback**: make problems visible fast, from production back to developers (tests, monitoring, alerts).
3. **Continual learning**: make it safe to experiment and learn from failure (blameless postmortems, game days).

Every stage of this track serves one of these. Pipelines serve flow. Observability serves feedback.
SRE practices serve learning.

## You already do some of this

Your `~/nix-conf` is **Infrastructure as Code**. Four machines are configured from one Git repo, and
`nd` deploys it. The `learn` check that stops a broken lab from deploying is **shift left**. This
track gives names to what you already do, then goes much further.

---

**Drill:** `learn devops drill` (the Foundations category).
**Next lesson:** the roadmap.
