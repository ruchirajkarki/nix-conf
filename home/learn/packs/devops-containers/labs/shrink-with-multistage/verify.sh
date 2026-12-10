#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
out=$(docker build -q -t "$LAB_PREFIX" . 2>&1) || fail "docker build failed:
$out"
size=$(docker image inspect -f '{{.Size}}' "$LAB_PREFIX")
[ "$size" -lt 30000000 ] || fail "Final image is $((size/1000000)) MB; it must be under 30 MB. Copy only the binary into a small base."
port=$(free_port)
docker rm -f "$LAB_PREFIX" >/dev/null 2>&1 || true
docker run -d --name "$LAB_PREFIX" -p "127.0.0.1:$port:8080" "$LAB_PREFIX" >/dev/null || fail "docker run failed"
wait_http "http://127.0.0.1:$port/" 15 || fail "Not answering on 8080: $(docker logs "$LAB_PREFIX" 2>&1 | tail -3)"
curl -s "http://127.0.0.1:$port/" | grep -q 'hello from go' || fail "Unexpected response"
docker rm -f "$LAB_PREFIX" >/dev/null
pass "Multi-stage image is $((size/1000000)) MB and still serves."
