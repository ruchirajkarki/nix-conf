#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
cat > work/servers.json <<'J'
{"checked_at":"2026-12-10T09:00:00Z","servers":[
 {"name":"web-01","region":"hel","healthy":true,"load":0.4},
 {"name":"web-02","region":"hel","healthy":false,"load":7.9},
 {"name":"db-01","region":"la","healthy":true,"load":1.2},
 {"name":"worker-03","region":"la","healthy":false,"load":0.0},
 {"name":"cache-01","region":"hel","healthy":true,"load":0.1}]}
J
