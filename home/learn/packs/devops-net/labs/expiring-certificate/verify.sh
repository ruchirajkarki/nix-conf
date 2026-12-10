#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f answer.txt ] || fail "Write the file name and CN to answer.txt"
answer_is answer.txt 1 admin.pem certs/admin.pem || fail "Line 1: '$(answers answer.txt | sed -n 1p)' doesn't expire first. Compare each notAfter."
answer_is answer.txt 2 admin.shop.example CN=admin.shop.example || fail "Line 2 should be that certificate's CN."
pass "admin.pem (admin.shop.example) expires in 12 days. Renew it!"
