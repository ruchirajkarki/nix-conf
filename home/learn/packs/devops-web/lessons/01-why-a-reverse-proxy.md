# Why put a reverse proxy in front of your app

Your app listens on `localhost:3000`. Users should reach `https://shop.example.com`. In between, you
almost always put a **reverse proxy**: nginx, Caddy, Traefik, or a cloud load balancer.

```
client ──HTTPS:443──> nginx ──HTTP──> app :3000
                        │      └────> app :3001   (second copy)
                        └── /static/ served straight from disk
```

## What the proxy does for you

| Job | Why not in the app? |
|---|---|
| **TLS termination** | one place for certificates; apps speak plain HTTP on the private network |
| **Routing** | `/api` to one service, `/` to another, `admin.` subdomain to a third |
| **Load balancing** | spread traffic over several app copies; skip one that's failing |
| **Static files** | nginx serves files far faster than an app process |
| **Protection** | rate limits, request size limits, timeouts, hiding internal ports |
| **Zero-downtime deploys** | point the upstream at the new version, then reload gracefully |

A **forward** proxy is the opposite: it acts for *clients* going out (corporate proxies, `HTTPS_PROXY`).

## Reading proxy errors

| You see | It means | Look at |
|---|---|---|
| **502 Bad Gateway** | nginx couldn't get a valid response: the app is down, on another port, or crashed mid-request | `error_log`: `connect() failed (111: Connection refused)` |
| **504 Gateway Timeout** | the app answered too slowly (`proxy_read_timeout`, 60 s by default) | slow queries, stuck workers |
| **413 Request Entity Too Large** | upload bigger than `client_max_body_size` (1 MB by default) | raise it for upload routes |

The error log usually names the exact cause. Read it before restarting anything.

---

**Drill:** the Concepts category.
**Next:** writing nginx config.
