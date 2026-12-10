#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f Dockerfile ] || fail "Create a Dockerfile"
out=$(docker build -q -t "$LAB_PREFIX" . 2>&1) || fail "docker build failed:
$out"
port=$(free_port)
docker rm -f "$LAB_PREFIX" >/dev/null 2>&1 || true
docker run -d --name "$LAB_PREFIX" -p "127.0.0.1:$port:8000" "$LAB_PREFIX" >/dev/null || fail "docker run failed"
wait_http "http://127.0.0.1:$port/" 15 || fail "The container isn't answering on 8000. docker logs: $(docker logs "$LAB_PREFIX" 2>&1 | tail -3)"
curl -s "http://127.0.0.1:$port/" | grep -q 'hello from the container' || fail "Unexpected response"
uid=$(docker exec "$LAB_PREFIX" id -u)
[ "$uid" != 0 ] || fail "The app runs as root (uid 0); add a user and USER"
cmd=$(docker image inspect -f '{{json .Config.Cmd}}' "$LAB_PREFIX")
case "$cmd" in *'"/bin/sh","-c"'*) fail "CMD uses the shell form ($cmd); use the JSON form so signals reach python";; esac
size=$(docker image inspect -f '{{.Size}}' "$LAB_PREFIX")
[ "$size" -lt 200000000 ] || fail "The image is $((size/1000000)) MB; use a slim or alpine base"
docker rm -f "$LAB_PREFIX" >/dev/null
pass "Image builds, serves on 8000, runs as uid $uid, exec-form CMD, $((size/1000000)) MB."
