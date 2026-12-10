#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
left=$(find logs -name '*.log' -mtime +7 | sort | tr '\n' ' ')
[ -z "$left" ] || fail "Old logs still here: $left"
for f in logs/app/app-today.log logs/nginx/access.log; do [ -f "$f" ] || fail "$f was new and should have been kept"; done
[ -f logs/app/notes.txt ] || fail "logs/app/notes.txt isn't a .log file; it should have been kept"
pass "Old logs gone, new logs and other files kept."
