#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f Caddyfile ] || fail "Create Caddyfile"
export XDG_DATA_HOME="$PWD/.caddy" XDG_CONFIG_HOME="$PWD/.caddy" CADDY_ADMIN="127.0.0.1:$(cat .ADMIN)"
out=$(caddy validate --config Caddyfile --adapter caddyfile 2>&1) || fail "caddy validate fails:
$out"
wait_http "http://127.0.0.1:$(cat BACKEND)/" 1 || echo_backend app "$(cat BACKEND)"
pkill -f "caddy run --config Caddyfile" 2>/dev/null || true
bg caddy caddy run --config Caddyfile --adapter caddyfile
trap stop_bg EXIT
wait_http "http://127.0.0.1:$(cat PORT)/" 10 || fail "Caddy isn't answering on port $(cat PORT): $(tail -3 "$LAB_ROOT/.caddy.log")"
r=$(curl -s "http://127.0.0.1:$(cat PORT)/menu")
[ "$(echo "$r" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("backend"))' 2>/dev/null)" = app ] || fail "Caddy isn't proxying to the app. Response: $r"
echo "$r" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["xff"] or "")' | grep -q 127.0.0.1 || fail "Expected X-Forwarded-For from Caddy"
pass "Caddy reverse-proxies to the app (and set X-Forwarded-For itself)."
