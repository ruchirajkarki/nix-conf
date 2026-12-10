#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
expected=$(printf 'name=shop\nport=8080\nreport_port=3000\nworkers=4')
[ "$(cat app.conf)" = "$expected" ] && pass "port is 8080 and nothing else changed (report_port is still 3000)."
grep -q '^report_port=8080' app.conf && fail "report_port changed too: anchor the pattern with ^port="
fail "app.conf should be exactly: name=shop / port=8080 / report_port=3000 / workers=4. Got: $(tr '\n' ' ' < app.conf)"
