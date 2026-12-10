#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
answer_is answer.txt 1 203.0.113.9 && answer_is answer.txt 2 198.51.100.23 && answer_is answer.txt 3 192.0.2.77 \
  && [ "$(answers answer.txt | wc -l | tr -d ' ')" = 3 ] && pass "Correct: 203.0.113.9, 198.51.100.23, 192.0.2.77."
fail "answer.txt should hold exactly 3 IPs, busiest first. You have: $(answers answer.txt | tr '\n' ' ')"
