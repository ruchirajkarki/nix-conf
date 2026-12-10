#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
wait_http "http://127.0.0.1:$(cat BACKEND)/" 1 || echo_backend app "$(cat BACKEND)"
[ -f nginx.conf ] || fail "nginx.conf is missing; the lab gave you a starter one"
nginx_down "$PWD"
out=$(nginx -e stderr -p "$PWD" -c "$PWD/nginx.conf" -g "pid $PWD/nginx.pid;" -t 2>&1) || fail "nginx -t fails:
$out"
trap 'nginx_down "$PWD"' EXIT
nginx_up "$PWD" || fail "nginx did not start: $(cat .nginx.out)"
wait_http "http://127.0.0.1:$(cat PORT)/" 5 || fail "nginx is not answering on port $(cat PORT): add a server block that listens on the port in the PORT file"
loc=$(curl -s -o /dev/null -w '%{http_code} %{redirect_url}' -H 'Host: shop.local' "http://127.0.0.1:$(cat PORT)/cart?x=1")
[ "$loc" = "301 https://shop.local/cart?x=1" ] || fail "HTTP port should answer '301 https://shop.local/cart?x=1'; got '$loc'"
r=$(curl -sk "https://127.0.0.1:$(cat TLS_PORT)/") || fail "No HTTPS answer on port $(cat TLS_PORT)"
[ "$(echo "$r" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("proto"))' 2>/dev/null)" = https ] || fail "HTTPS works? The app should see X-Forwarded-Proto: https. Got: $r"
cn=$(echo | openssl s_client -connect "127.0.0.1:$(cat TLS_PORT)" 2>/dev/null | openssl x509 -noout -subject 2>/dev/null)
case "$cn" in *shop.local*) ;; *) fail "nginx isn't serving tls/cert.pem (subject: $cn)";; esac
pass "HTTPS terminates in nginx, the app sees https, and HTTP redirects with 301."
