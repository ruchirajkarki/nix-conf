# The roadmap: how this track is organised

This track follows the order of the community DevOps roadmap at roadmap.sh, from zero to advanced.
Each stage is its own `learn` pack. Run `learn` to see them all with your progress.

| Stage | Pack | You will be able to |
|---|---|---|
| 0 | `devops` | explain DevOps, CALMS, the Three Ways and the DORA metrics |
| 1 | `devops-linux` | live in the shell: files, permissions, processes, services, text pipelines |
| 2 | `devops-net` | reason about IP, ports, DNS, HTTP, TLS; use SSH keys, configs and tunnels |
| 3 | `devops-scripting` | write safe Bash automation (and know when to switch to Python) |
| 4 | `devops-web` | put nginx/Caddy in front of apps: reverse proxy, TLS, load balancing |
| 5 | `devops-containers` | build small, safe Docker images; run stacks with Compose |
| 6 | `devops-ci` | build CI/CD pipelines in GitHub Actions; deploy safely |
| 7 | `devops-iac` | provision infrastructure with OpenTofu (Terraform), state and modules |
| 8 | `devops-config` | configure servers with Ansible: idempotent playbooks, roles, vault |
| 9 | `devops-k8s` | run, expose, configure, scale and debug apps on Kubernetes |
| 10 | `devops-observe` | metrics, logs and traces; PromQL; alerts that matter |
| 11 | `devops-gitops` | GitOps with Argo CD; secrets with sops + age |
| 12 | `devops-cloud` | AWS fundamentals (IAM, S3, VPC, queues, serverless) on the floci emulator |
| 13 | `devops-sre` | SLOs, error budgets, incidents, postmortems, designing for failure |

## How to study one stage

1. **Read the lessons in order**: `learn devops-linux read`, or the Lessons tab (key `5`) in the TUI.
2. **Drill daily**: `learn devops-linux drill`. Spaced repetition decides what is due. Ten minutes a day beats two hours on Sunday.
3. **Do the labs**: `learn devops-linux lab`. Each lab drops you in a throwaway sandbox with a goal. Leave the shell with `exit` and `learn` checks your work.
4. **Move on** when you have mastered most of the stage's items and solved its labs. Some stages build on earlier ones (Kubernetes assumes containers), so keep the order.

## Labs that need real infrastructure

Most labs run anywhere, even inside the Nix build. A few need more, shown as "Needs:" in the lab list:

- `docker`: a running Docker daemon. On the Mac, run `colima start`. gorkha and ktm already have one.
- `k8s`: a Kubernetes cluster. Create one with `kind create cluster --name learn`.
- `floci`: the floci AWS emulator. It runs on **ktm**, and every machine's `FLOCI_ENDPOINT` points at it
  over Tailscale. It is a fake AWS, so you can't spend money or break a real account.
- `network`: internet access, for pulling images.

## Progress follows you

Progress is saved per machine in `~/.local/state/learn/<pack>.json`. Run
`learn <pack> sync` to merge it through your second-brain vault before switching machines.

---

**Next lesson:** measuring DevOps with DORA.
