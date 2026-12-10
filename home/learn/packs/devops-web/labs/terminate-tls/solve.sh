#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > nginx.conf <<C
events {}
http {
  access_log logs/access.log;
  server {
    listen 127.0.0.1:$(cat PORT);
    return 301 https://\$host\$request_uri;
  }
  server {
    listen 127.0.0.1:$(cat TLS_PORT) ssl;
    ssl_certificate tls/cert.pem;
    ssl_certificate_key tls/key.pem;
    location / {
      proxy_pass http://127.0.0.1:$(cat BACKEND);
      proxy_set_header Host \$host;
      proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
      proxy_set_header X-Forwarded-Proto \$scheme;
    }
  }
}
C
