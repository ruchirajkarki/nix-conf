# Workloads and Services

## Pods, and why you never create them directly

A **pod** is one or more containers sharing an IP and volumes. Pods are disposable: they die with
their node and are never "repaired", only replaced. So you create a **controller** that makes pods
for you:

| Workload | Use for |
|---|---|
| **Deployment** | stateless apps (web, API). N identical replicas, rolling updates |
| **StatefulSet** | databases and clustered apps: stable names `db-0`, own volume each |
| **DaemonSet** | one per node: log shippers, monitoring agents |
| **Job / CronJob** | run to completion: migrations, backups, reports |

## A Deployment, annotated

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  labels: { app: web }
spec:
  replicas: 3
  selector:
    matchLabels: { app: web }        # which pods this Deployment owns...
  template:                          # ...and the pod it creates
    metadata:
      labels: { app: web }           # must match the selector
    spec:
      containers:
        - name: web
          image: nginx:1.27-alpine
          ports:
            - containerPort: 80
```

**Labels and selectors** are how Kubernetes objects find each other. If the template's labels don't
match the selector, the API rejects the Deployment.

## Services: a stable address for moving pods

Pod IPs change on every restart. A **Service** gives a stable virtual IP and a DNS name, and
load-balances to whichever pods currently match its selector:

```yaml
apiVersion: v1
kind: Service
metadata:
  name: web
spec:
  selector: { app: web }       # route to pods labelled app=web
  ports:
    - port: 80                 # the Service's port
      targetPort: 80           # the container's port
  type: ClusterIP              # internal only (the default)
```

Other pods reach it at `http://web` (same namespace) or `web.<namespace>.svc.cluster.local`.

| Type | Reachable from |
|---|---|
| ClusterIP | inside the cluster |
| NodePort | `<any node IP>:30000-32767` |
| LoadBalancer | a cloud load balancer's public IP |

For HTTP, an **Ingress** (host and path rules, TLS) in front of ClusterIP Services is the usual way
in. It's nginx (stage 4) again, managed by Kubernetes.

## Namespaces

Namespaces split one cluster into separate spaces for names, quotas and permissions:
`kubectl get pods -n shop`. The labs use a fresh namespace per lab.

---

**Drill:** the Workloads, Basics and Networking categories.
**Labs:** `write-a-deployment`, `wire-a-service`.
