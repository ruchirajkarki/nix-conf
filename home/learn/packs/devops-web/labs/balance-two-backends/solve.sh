#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > nginx.conf <<C
events {}
http {
  access_log logs/access.log;
  upstream app {
    server 127.0.0.1:$(cat BLUE);
    server 127.0.0.1:$(cat GREEN);
  }
  server {
    listen 127.0.0.1:$(cat PORT);
    location / { proxy_pass http://app; }
  }
}
C
