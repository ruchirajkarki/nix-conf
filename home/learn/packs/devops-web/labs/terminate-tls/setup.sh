#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir -p work/tls
free_port > work/PORT; free_port > work/TLS_PORT; free_port > work/BACKEND
openssl req -x509 -newkey rsa:2048 -nodes -keyout work/tls/key.pem -out work/tls/cert.pem -days 30 -subj /CN=shop.local >/dev/null 2>&1
echo_backend app "$(cat work/BACKEND)"
mkdir -p work/logs
cat > work/nginx.conf <<'N'
# Starter config: the lab runs nginx as you (not root), with this folder as its
# prefix, so logs go to logs/ here instead of /var/log/nginx.
events {}

http {
  access_log logs/access.log;

  # TODO: your server block(s) here
}
N
cat > work/nginx.sh <<'N'
#!/bin/sh
# nginx.sh test|start|stop|reload - run nginx as you, with this folder as its prefix
cd "$(dirname "$0")"
case "$1" in
  test)   exec nginx -e stderr -p "$PWD" -c "$PWD/nginx.conf" -g "pid $PWD/nginx.pid;" -t ;;
  start)  exec nginx -e stderr -p "$PWD" -c "$PWD/nginx.conf" -g "pid $PWD/nginx.pid;" ;;
  stop)   [ -f nginx.pid ] && kill "$(cat nginx.pid)" ;;
  reload) [ -f nginx.pid ] && kill -HUP "$(cat nginx.pid)" ;;
  *) echo "usage: sh nginx.sh test|start|stop|reload" >&2; exit 1 ;;
esac
N
