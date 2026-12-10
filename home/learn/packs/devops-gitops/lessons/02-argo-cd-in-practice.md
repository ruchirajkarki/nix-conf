# Argo CD in practice

Argo CD runs in the cluster (usually namespace `argocd`) and watches **Application** resources:

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: shop
  namespace: argocd
spec:
  project: default
  source:
    repoURL: https://git.example.com/shop/deploy.git
    path: overlays/prod            # a Kustomize overlay, a Helm chart, or plain YAML
    targetRevision: main           # branch, tag or commit
  destination:
    server: https://kubernetes.default.svc     # the cluster Argo CD runs in
    namespace: shop
  syncPolicy:
    automated:
      prune: true                  # delete what was removed from Git
      selfHeal: true               # revert manual changes in the cluster
    syncOptions:
      - CreateNamespace=true
```

## Reading its state

- **Sync status**: *Synced* (live matches Git) or *OutOfSync* (Git changed, or someone changed the
  cluster).
- **Health**: *Healthy*, *Progressing* (rolling out), *Degraded* (applied, but pods are failing:
  go back to the stage 9 debugging table).

## The three settings that matter

| Setting | Off | On |
|---|---|---|
| `automated` | you click Sync | Git changes apply automatically |
| `prune` | resources removed from Git stay running | they're deleted |
| `selfHeal` | `kubectl edit` changes stay until the next commit | reverted within minutes |

With `selfHeal` on, an emergency `kubectl scale` gets undone. That's the point: make the change in Git.

## Scaling up

- **App of apps**: one Application whose path contains other Application manifests. Bootstrap a
  whole cluster from one root.
- **ApplicationSet**: generate Applications from a template, for each folder in a repo or each
  registered cluster.
- **Flux** does the same job with separate controllers (`GitRepository`, `Kustomization`,
  `HelmRelease`) and no built-in UI. The principles are identical.

---

**Drill:** the Argo CD category.
**Lab:** `declare-an-argo-app`.
