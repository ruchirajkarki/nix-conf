# Toil, game days, and where to go next

## Eliminating toil

**Toil** is manual, repetitive, automatable operational work with no enduring value — restarting crashed processes, manually rotating certs, copying env vars by hand. SRE teams cap toil below 50% so the other half goes into automation and reliability engineering that permanently removes classes of work.

## Game days and chaos engineering

You don't know if backups restore or alerts fire until you test them:

- **Game day**: scheduled drill during business hours (fail a replica, simulate a bad release) to exercise runbooks and roles.
- **Chaos engineering**: define steady state (your SLO), hypothesize it holds under a fault (latency, killed pod), inject the fault with a small blast radius, and fix whatever breaks.

## Completing the DevOps track

You now have the full roadmap from Stage 0 (DevOps culture & DORA) through Linux, networking, scripting, web servers, containers, CI/CD, OpenTofu IaC, Ansible, Kubernetes, observability, GitOps/secrets, AWS on floci, and SRE. Keep drilling weak cards with `learn <stage> drill --mode weak`, sync progress across machines with `learn <stage> sync`, and apply these patterns directly on your real projects.
