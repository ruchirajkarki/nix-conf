#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f answer.txt ] || fail "Write 5 answers to answer.txt"
n=0
for want in canary feature-flag blue-green recreate rolling; do
  n=$((n + 1))
  got=$(answers answer.txt | sed -n "${n}p" | tr 'A-Z_ ' 'a-z--')
  case "$got" in "$want"|"$want"s) ;; *) fail "Scenario $n: '$got' isn't the best fit. Re-read lesson 3.";; esac
done
pass "All 5 strategies match their scenarios."
