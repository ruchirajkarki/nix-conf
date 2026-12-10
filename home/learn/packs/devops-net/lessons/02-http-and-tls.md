# HTTP and TLS

## HTTP in one picture

```
> GET /api/items HTTP/1.1          <- method, path, version
> Host: shop.example.com           <- headers
> Authorization: Bearer eyJ...
>
< HTTP/1.1 200 OK                  <- status code
< Content-Type: application/json
<
< [{"id":1,"name":"tea"}]          <- body
```

`curl -v` shows exactly this. **Methods**: GET (read), POST (create), PUT (replace), PATCH
(partial update), DELETE.

## Status codes: whose fault is it?

| Class | Meaning | Ones you'll see |
|---|---|---|
| 2xx | success | 200 OK, 201 Created, 204 No Content |
| 3xx | go elsewhere | 301 permanent, 302/307 temporary, 304 Not Modified (cache) |
| 4xx | the **request** is wrong | 400 Bad Request, **401** not logged in, **403** logged in but not allowed, 404, 429 rate limited |
| 5xx | the **server** failed | 500 app crashed, **502** proxy got no/garbage answer from upstream, **503** overloaded/maintenance, **504** upstream too slow |

Put nginx in front of an app and stop the app, and you get **502**. That makes it the most common
"the app is down" signal in stage 4.

```sh
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:8080/health   # status only
curl -I https://example.com        # headers only (HEAD request)
curl -L http://example.com         # follow redirects
```

## TLS: the S in HTTPS

TLS does two jobs:

1. **Encryption**: nobody on the path can read or change the traffic.
2. **Identity**: the server proves it really is `shop.example.com` with a **certificate**.

A certificate holds a subject (the name), validity dates, and a public key, and is signed by a
**Certificate Authority (CA)** your system already trusts. Servers usually send an **intermediate**
certificate too, building a chain up to the root CA.

```sh
openssl x509 -in cert.pem -noout -subject -enddate      # who, and when it expires
openssl s_client -connect example.com:443 -servername example.com </dev/null   # live chain
```

Let's Encrypt issues free certificates valid for **90 days**, renewed automatically by tools like
Caddy and certbot. An expired certificate is one of the most common self-inflicted outages. Monitor
the expiry dates.

---

**Drill:** the HTTP and TLS categories.
**Labs:** `find-the-failing-endpoint`, `expiring-certificate`.
