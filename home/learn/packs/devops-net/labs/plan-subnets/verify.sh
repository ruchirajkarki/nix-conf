#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f answer.txt ] || fail "Write your answers to answer.txt, one per line."
answer_is answer.txt 1 64 || fail "Q1: a /26 has 2^(32-26) addresses. Not '$(answers answer.txt | sed -n 1p)'."
answer_is answer.txt 2 192.168.5.255 || fail "Q2: a /23 spans two /24s: 192.168.4.0 - 192.168.5.255."
answer_is answer.txt 3 yes Yes YES || fail "Q3: 172.16.0.0/12 covers 172.16.0.0 - 172.31.255.255."
answer_is answer.txt 4 10.0.0.128/26 || fail "Q4: the /26s start at .0, .64, .128, .192."
answer_is answer.txt 5 /23 23 || fail "Q5: /24 holds 254 hosts (too few); /23 holds 510."
pass "All 5 correct."
