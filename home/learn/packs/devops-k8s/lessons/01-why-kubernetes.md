# Why Kubernetes

Compose (stage 5) runs a stack on **one** machine. What happens when you have 30 services on 10
machines, a machine dies at 3 a.m., or a deploy must not drop a single request? You need something
that places containers on machines, restarts them, scales them and rolls out new versions, all
automatically. That's an **orchestrator**, and Kubernetes (k8s) is the standard one.

## The one idea: desired state + reconciliation

You don't tell Kubernetes *what to do*. You tell it *what should exist*:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 3          # desired state
  ...
```

**Controllers** run endless loops: compare `spec` (desired) with `status` (actual), then act to close
the gap. Delete a pod and the Deployment's controller sees 2 of 3 and creates another. A node dies,
its pods are rescheduled elsewhere. This is the same declarative idea as OpenTofu and Nix, but it
runs continuously.

## The parts

```
             kubectl ──> API server ──> etcd (the cluster's state)
                            │
              scheduler (places pods on nodes)   controllers (reconcile)
                            │
   node 1: kubelet + runtime     node 2: kubelet + runtime     ...
           [pod][pod]                    [pod]
```

- **API server**: the front door. Everything, including kubectl, CI and controllers, talks to it.
- **etcd**: key-value store holding every object.
- **Scheduler**: picks a node for each new pod, based on requests, affinity and taints.
- **kubelet**: the agent on each node that starts and stops containers.

## Is it worth it?

Kubernetes is powerful and complex. For one app on one VPS (like 8848soft on gorkha), Compose plus
a good pipeline is often the right answer. Kubernetes pays off with many services, many machines, or
teams that need self-service deploys. Knowing it is still essential: most DevOps jobs and most
modern tools assume it.

## Your practice cluster

```sh
kind create cluster --name learn     # Kubernetes in Docker containers (colima on the Mac)
kubectl get nodes                    # one control-plane node, Ready
kind delete cluster --name learn     # when done
```

kind and kubectl are installed on all your machines with `learn`. The live labs in this stage need
this cluster to be running.

---

**Drill:** the Architecture category.
**Next:** workloads and services.
