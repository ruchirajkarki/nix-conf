#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f compose.yaml ] || [ -f docker-compose.yml ] || fail "Create compose.yaml"
out=$(docker compose config -q 2>&1) || fail "compose file is invalid:
$out"
docker compose config --format json | python3 -c '
import json, sys
c = json.load(sys.stdin)["services"]
assert "web" in c and "cache" in c, "need services web and cache"
assert c["cache"].get("healthcheck"), "cache needs a healthcheck"
dep = c["web"].get("depends_on", {}).get("cache", {})
assert dep.get("condition") == "service_healthy", "web must depend on cache with condition: service_healthy"
ports = c["web"].get("ports", [])
assert any(p.get("host_ip") == "127.0.0.1" for p in ports), "publish web on 127.0.0.1 only"
' 2>"$LAB_ROOT/.cfgerr" || fail "$(tail -1 "$LAB_ROOT/.cfgerr" | sed 's/^AssertionError: //')"
out=$(docker compose up -d --build --wait 2>&1) || fail "docker compose up failed:
$(echo "$out" | tail -5)"
a=$(curl -s "http://127.0.0.1:$(cat PORT)/" | sed 's/visits=//'); b=$(curl -s "http://127.0.0.1:$(cat PORT)/" | sed 's/visits=//')
[ -n "$a" ] && [ "$b" -gt "$a" ] 2>/dev/null || fail "Expected the visit count to go up; got '$a' then '$b'"
pass "web and a healthy cache are up; visits went $a -> $b."
