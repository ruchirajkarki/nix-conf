# nginx from zero

## The smallest useful config

```nginx
events {}

http {
  server {
    listen 8080;
    server_name shop.local;

    location / {
      root /srv/site;           # files come from here
      index index.html;
    }
  }
}
```

- `events {}` is required, even when empty.
- `http { }` holds one or more `server` blocks (virtual hosts). nginx picks one by `listen` port,
  then by matching `server_name` against the request's `Host` header.
- `location` blocks match the path. Prefix matches (`location /api/`) pick the longest match;
  `location = /health` is exact; `location ~ \.php$` is a regex.

## Proxying to an app

```nginx
location / {
  proxy_pass http://127.0.0.1:3000;
  proxy_set_header Host $host;                                   # keep the original domain
  proxy_set_header X-Real-IP $remote_addr;                       # the client's IP
  proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;   # the chain of IPs
  proxy_set_header X-Forwarded-Proto $scheme;                    # http or https
}
```

Without these headers, the app thinks every request comes from nginx's own IP, to the backend's
address, over plain HTTP. Its logs, rate limits and generated links are then all wrong.

## Several backends

```nginx
upstream app {
  least_conn;                                     # default is round robin
  server 127.0.0.1:3001 max_fails=3 fail_timeout=30s;
  server 127.0.0.1:3002 max_fails=3 fail_timeout=30s;
}
server {
  listen 80;
  location / { proxy_pass http://app; }
}
```

`max_fails` and `fail_timeout` form a *passive* health check: after 3 failures nginx skips that
server for 30 s.

## The safe change routine

```sh
sudo nginx -t                     # test syntax and files
sudo systemctl reload nginx       # graceful: old workers finish, new ones take over
tail -f /var/log/nginx/error.log  # watch for problems
```

Never `restart` when `reload` will do, and never reload before `nginx -t` passes.

## In the labs

The labs run nginx as you, not root, on a high port, with the lab folder as nginx's prefix:

```sh
nginx -e stderr -p "$PWD" -c "$PWD/nginx.conf" -t      # test
nginx -e stderr -p "$PWD" -c "$PWD/nginx.conf"         # start
nginx -e stderr -p "$PWD" -c "$PWD/nginx.conf" -s stop # stop
```

---

**Drill:** the nginx config, Proxying and Operations categories.
**Labs:** `serve-a-static-site`, `proxy-with-real-headers`, `balance-two-backends`.
