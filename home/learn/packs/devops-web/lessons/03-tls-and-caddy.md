# TLS termination, redirects and Caddy

## HTTPS in nginx

```nginx
server {
  listen 80;
  server_name shop.example.com;
  return 301 https://$host$request_uri;      # send every HTTP request to HTTPS
}

server {
  listen 443 ssl;
  server_name shop.example.com;
  ssl_certificate     /etc/letsencrypt/live/shop.example.com/fullchain.pem;
  ssl_certificate_key /etc/letsencrypt/live/shop.example.com/privkey.pem;
  ssl_protocols TLSv1.2 TLSv1.3;

  location / {
    proxy_pass http://127.0.0.1:3000;
    proxy_set_header Host $host;
    proxy_set_header X-Forwarded-Proto $scheme;    # the app learns the client used https
  }
}
```

- `fullchain.pem` contains your certificate **plus** the intermediates. If you serve only the leaf
  certificate, some clients fail with "unable to get local issuer certificate".
- 301 is *permanent*, and browsers cache it. Use 302 while testing.
- Certificates come from Let's Encrypt via the **ACME** protocol. With nginx, `certbot --nginx`
  gets and renews them.

## Caddy: HTTPS by default

Caddy's selling point is **automatic HTTPS**. Name a domain and it gets and renews the certificate
by itself:

```
shop.example.com {
  reverse_proxy localhost:3000
}

api.example.com {
  reverse_proxy localhost:8001 localhost:8002 {
    lb_policy least_conn
    health_uri /health
  }
}
```

Caddy sets `X-Forwarded-For` and `X-Forwarded-Proto` for you. To serve plain HTTP on a port (as in the
labs), write the address as `http://:8080` or `:8080`.

```sh
caddy validate --config Caddyfile --adapter caddyfile
caddy run --config Caddyfile --adapter caddyfile
caddy fmt --overwrite Caddyfile
```

**nginx or Caddy?** Caddy suits small setups and anything where automatic certificates matter most.
nginx is everywhere, very tunable, and what you'll meet in most existing systems and as the
Kubernetes ingress (stage 9). Know both.

---

**Drill:** the TLS and Caddy categories.
**Labs:** `terminate-tls`, `caddy-in-front`.
