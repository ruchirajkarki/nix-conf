# GitOps principles

In stage 6, CI **pushed** deployments: the pipeline held cluster credentials and ran
`kubectl apply`. GitOps flips that around.

## The four principles (OpenGitOps)

1. **Declarative**: the whole system is described as desired state (manifests, Helm values, Kustomize).
2. **Versioned and immutable**: that state lives in Git, so every change is a commit with an author,
   a review and history.
3. **Pulled automatically**: an agent *inside* the cluster pulls the desired state from Git.
4. **Continuously reconciled**: the agent keeps comparing live and desired state, and corrects drift.

```
dev ──PR──> Git (deploy repo) <──pull── Argo CD (in cluster) ──apply──> cluster
                                         └── sees manual kubectl edit ──> reverts it
```

## Why pull beats push

| | Push (CI runs kubectl) | Pull (GitOps) |
|---|---|---|
| Cluster credentials | stored in CI | stay in the cluster |
| Manual drift | stays until the next deploy | reverted automatically (self-heal) |
| What's deployed? | check the cluster | read Git |
| Rollback | re-run an old pipeline | `git revert` |
| Audit trail | CI logs | Git history |

## The usual setup

- **App repo**: code plus a Dockerfile. CI tests, builds and pushes the image `shop:1.4.2`.
- **Deploy repo** (or a `deploy/` folder): Kustomize or Helm per environment. CI (or a bot like
  Renovate or Argo CD Image Updater) opens a PR changing the image tag.
- **Promotion**: the same tag moves `staging/` to `prod/` through a PR that someone reviews.

You already know every piece: Kustomize overlays (stage 9), CI building images (stages 5 and 6),
and reconciliation loops (Kubernetes itself). GitOps connects them.

---

**Drill:** the GitOps category.
**Next:** Argo CD in practice.
