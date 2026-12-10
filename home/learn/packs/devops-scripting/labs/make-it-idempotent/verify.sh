#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
bash provision.sh "$t" >/dev/null 2>&1 || fail "First run failed"
bash provision.sh "$t" >/dev/null 2>&1 || fail "Second run failed: each step must tolerate already being done"
[ "$(grep -c '^max_connections=200$' "$t/app.conf")" = 1 ] || fail "app.conf has the line $(grep -c '^max_connections=200$' "$t/app.conf") times after two runs; want exactly 1"
[ -d "$t/releases/v2" ] || fail "releases/v2 should exist"
[ "$(cd "$t" && readlink current)" = releases/v2 ] || fail "current should point at releases/v2"
[ -L "$t/releases/v2/v2" ] && fail "ln created current *inside* releases/v2 on the 2nd run: use ln -sfn"
pass "Runs twice cleanly with one config line and the right symlink."
