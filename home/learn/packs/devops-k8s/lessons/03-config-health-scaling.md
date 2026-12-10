# Config, health and scaling

## Config: ConfigMaps and Secrets

Keep config out of images. The same image runs everywhere, with config injected per environment:

```yaml
envFrom:
  - configMapRef: { name: web-config }       # every key becomes an env var
  - secretRef:    { name: web-secrets }
volumeMounts:
  - { name: conf, mountPath: /etc/web }      # or mount keys as files
```

**Secrets are only base64-encoded, not encrypted.** Anyone who can read Secrets in a namespace can
decode them. Enable encryption at rest, restrict RBAC, and don't commit them as plain YAML. Stage 11
covers sops and External Secrets.

## Health: probes

```yaml
readinessProbe:              # "can I send you traffic?"  no -> removed from Service endpoints
  httpGet: { path: /health, port: 8080 }
  periodSeconds: 5
livenessProbe:               # "are you stuck?"  fails -> container restarted
  httpGet: { path: /health, port: 8080 }
  initialDelaySeconds: 10
startupProbe:                # slow starters: hold off the other probes until this passes
  httpGet: { path: /health, port: 8080 }
  failureThreshold: 30
```

Readiness is what makes rolling updates seamless: new pods get traffic only once they're ready.
Keep **liveness** checks shallow. If liveness checks the database, a DB blip restarts every pod at
once.

## Resources: requests and limits

```yaml
resources:
  requests: { cpu: 100m, memory: 64Mi }    # reserved: used by the scheduler
  limits:   { memory: 128Mi }              # cap: over it = OOMKilled
```

`100m` is 0.1 CPU. Over its **CPU** limit a container is throttled. Over its **memory** limit it is
killed (`OOMKilled`, exit 137). Without requests the scheduler is guessing, and noisy neighbours win.

## Scaling and rollouts

```sh
kubectl scale deployment web --replicas=5
kubectl autoscale deployment web --min=2 --max=10 --cpu-percent=70   # HPA (needs metrics-server)
kubectl set image deployment/web web=nginx:1.27.3-alpine              # starts a rolling update
kubectl rollout status deployment/web
kubectl rollout history deployment/web
kubectl rollout undo deployment/web                                   # back to the previous version
```

A rolling update creates a new ReplicaSet and shifts pods over gradually (`maxSurge`,
`maxUnavailable`). If the new pods never become ready, the rollout stalls instead of taking the
site down. Then `rollout undo` is your one-command rollback (stage 6).

---

**Drill:** the Configuration, Health and Scaling categories.
**Lab:** `roll-back-a-bad-release`.
