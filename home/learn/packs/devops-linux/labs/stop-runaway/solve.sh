#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
kill "$(cat runaway.pid)"
for _ in 1 2 3 4 5 6 7 8 9 10; do kill -0 "$(cat runaway.pid)" 2>/dev/null || break; sleep 0.2; done
