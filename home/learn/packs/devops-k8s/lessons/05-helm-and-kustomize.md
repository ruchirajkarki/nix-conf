# Helm and Kustomize: managing YAML at scale

One app in three environments, with slightly different replicas, images, domains and resources.
Copy-pasting YAML three times drifts fast. There are two standard answers, and you'll meet both.

## Kustomize: patch a base

```
k8s/
├── base/
│   ├── kustomization.yaml     # resources: [deployment.yaml, service.yaml]
│   ├── deployment.yaml
│   └── service.yaml
└── overlays/
    └── prod/
        └── kustomization.yaml
```

```yaml
# overlays/prod/kustomization.yaml
resources:
  - ../../base
namePrefix: prod-
labels:
  - pairs: { env: prod }
    includeSelectors: false
replicas:
  - name: web
    count: 4
images:
  - name: nginx
    newTag: 1.27.3-alpine
```

```sh
kustomize build overlays/prod      # print the result
kubectl apply -k overlays/prod     # kustomize is built into kubectl
```

No templating language: the base is valid YAML on its own, and overlays transform it.

## Helm: templated packages

A **chart** is templates plus a `values.yaml` of defaults:

```yaml
# chart/templates/deployment.yaml (excerpt)
spec:
  replicas: {{ .Values.replicaCount }}
  template:
    spec:
      containers:
        - image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
```

```sh
helm template shop ./chart -f prod-values.yaml      # render to YAML, install nothing
helm upgrade --install shop ./chart -f prod-values.yaml -n shop
helm list -n shop; helm rollback shop 1 -n shop
```

Helm's strength is **installing other people's software**: ingress-nginx, cert-manager,
kube-prometheus-stack and Argo CD are all one `helm install` with your values file.

**Rule of thumb:** use Helm to install third-party apps, and Kustomize (or Helm) for your own. Either
way, render the output and review it (`helm template`, `kustomize build`) before applying, the same
way you read `tofu plan`.

---

**Drill:** the Packaging category.
**Labs:** `kustomize-for-prod`, `helm-values-for-prod`.
