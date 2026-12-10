#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > nginx.conf <<C
events {}
http {
  access_log logs/access.log;
  server {
    listen 127.0.0.1:$(cat PORT);
    location / { root site; index index.html; }
  }
}
C
