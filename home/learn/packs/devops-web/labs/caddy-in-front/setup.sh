#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
free_port > work/PORT; free_port > work/BACKEND; free_port > work/.ADMIN
echo_backend app "$(cat work/BACKEND)"
cat > work/caddy.sh <<'N'
#!/bin/sh
cd "$(dirname "$0")"
export XDG_DATA_HOME="$PWD/.caddy" XDG_CONFIG_HOME="$PWD/.caddy" CADDY_ADMIN="127.0.0.1:$(cat .ADMIN)"
exec caddy run --config Caddyfile --adapter caddyfile
N
