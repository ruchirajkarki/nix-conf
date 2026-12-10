#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
pid=$(cat runaway.pid)
if kill -0 "$pid" 2>/dev/null; then fail "runaway-worker (PID $pid) is still running"; fi
pass "runaway-worker is stopped."
