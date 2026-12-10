#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f answer.txt ] || fail "Write the failing path to answer.txt"
answer_is answer.txt 1 /payments payments && pass "/payments returns 503."
fail "'$(answers answer.txt | head -1)' isn't it. 404 and 301 aren't 503 (Service Unavailable)."
