#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
wait_http "http://127.0.0.1:$(cat BLUE)/" 1 || echo_backend blue "$(cat BLUE)"
wait_http "http://127.0.0.1:$(cat GREEN)/" 1 || echo_backend green "$(cat GREEN)"
[ -f nginx.conf ] || fail "nginx.conf is missing; the lab gave you a starter one"
nginx_down "$PWD"
out=$(nginx -e stderr -p "$PWD" -c "$PWD/nginx.conf" -g "pid $PWD/nginx.pid;" -t 2>&1) || fail "nginx -t fails:
$out"
trap 'nginx_down "$PWD"' EXIT
nginx_up "$PWD" || fail "nginx did not start: $(cat .nginx.out)"
wait_http "http://127.0.0.1:$(cat PORT)/" 5 || fail "nginx is not answering on port $(cat PORT): add a server block that listens on the port in the PORT file"
seen=$(for i in 1 2 3 4 5 6 7 8; do curl -s "http://127.0.0.1:$(cat PORT)/" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("backend"))' 2>/dev/null; done | sort -u | tr '\n' ' ')
[ "$seen" = "blue green " ] && pass "Traffic is spread across blue and green."
fail "Over 8 requests only these backends answered: '$seen'. Put both in one upstream."
