# Debugging broken pods

Almost every Kubernetes incident starts with `kubectl get pods` showing something other than
`Running` and `READY 1/1`. Learn this table:

| STATUS | Usually means | Next command |
|---|---|---|
| `Pending` | no node can fit it (requests too big), or a PVC can't bind | `kubectl describe pod` → Events |
| `ImagePullBackOff` / `ErrImagePull` | wrong image name or tag, private registry without credentials | `kubectl describe pod` → Events |
| `CrashLoopBackOff` | the container starts and exits repeatedly | `kubectl logs <pod> --previous` |
| `OOMKilled` (in describe) | exceeded its memory limit | raise the limit or fix the leak |
| `Running` but `0/1 READY` | readiness probe failing | `kubectl describe pod` → probe events, then logs |
| `CreateContainerConfigError` | missing ConfigMap/Secret or key | `kubectl describe pod` |

## The debugging loop

```sh
kubectl get pods -n shop                         # what's wrong?
kubectl describe pod web-7d9f-abc -n shop        # Events at the bottom say WHY
kubectl logs web-7d9f-abc -n shop --previous     # what it printed before it died
kubectl get events -n shop --sort-by=.lastTimestamp | tail -20
kubectl exec -it web-7d9f-abc -n shop -- sh      # look inside (if it stays up)
kubectl port-forward -n shop svc/web 8080:80     # test it from your laptop
```

## Fix the source, not the pod

Pods belong to a Deployment, so editing or deleting a pod is pointless: the controller recreates it
from the template. Fix the **Deployment** (`kubectl set image`, `kubectl edit`, or better, change the
manifest in Git and apply). The rollout then replaces the broken pods.

## Service routes nowhere?

```sh
kubectl get endpoints web -n shop      # empty = no READY pods match the selector
kubectl get pods -n shop --show-labels # compare the labels with the Service selector
```

An empty endpoints list almost always means a label or selector mismatch, or pods that aren't ready.

---

**Drill:** the Debugging category.
**Lab:** `fix-the-image-pull`.
