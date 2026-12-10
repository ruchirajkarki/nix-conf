#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f nginx.conf ] || fail "nginx.conf is missing; the lab gave you a starter one"
nginx_down "$PWD"
out=$(nginx -e stderr -p "$PWD" -c "$PWD/nginx.conf" -g "pid $PWD/nginx.pid;" -t 2>&1) || fail "nginx -t fails:
$out"
trap 'nginx_down "$PWD"' EXIT
nginx_up "$PWD" || fail "nginx did not start: $(cat .nginx.out)"
wait_http "http://127.0.0.1:$(cat PORT)/" 5 || fail "nginx is not answering on port $(cat PORT): add a server block that listens on the port in the PORT file"
curl -s "http://127.0.0.1:$(cat PORT)/" | grep -q 'Welcome to the shop' || fail "/ doesn't return site/index.html"
curl -s "http://127.0.0.1:$(cat PORT)/about.html" | grep -q 'About us' || fail "/about.html doesn't return the about page"
[ "$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$(cat PORT)/nope")" = 404 ] || fail "/nope should be 404"
pass "nginx serves the site: / and /about.html work, unknown paths 404."
