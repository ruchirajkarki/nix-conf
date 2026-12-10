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
r=$(curl -s -H 'Host: shop.local' "http://127.0.0.1:$(cat PORT)/orders")
[ "$(echo "$r" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("backend"))' 2>/dev/null)" = app ] || fail "nginx isn't proxying to the app on port $(cat BACKEND). Response: $r"
[ "$(echo "$r" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["path"])')" = /orders ] || fail "The app saw path $(echo "$r" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["path"])') instead of /orders"
[ "$(echo "$r" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["host"])')" = shop.local ] || fail "The app saw Host: $(echo "$r" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["host"])') - set proxy_set_header Host \$host;"
echo "$r" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["xff"] or "")' | grep -q 127.0.0.1 || fail "The app got no client IP in X-Forwarded-For"
[ "$(echo "$r" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["proto"])')" = http ] || fail "Set X-Forwarded-Proto to \$scheme"
pass "nginx proxies with Host, X-Forwarded-For and X-Forwarded-Proto intact."
