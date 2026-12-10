#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ "$(answers answer.txt | tr '\n' '|')" = "payments 9|orders 6|auth 2|" ] && pass "payments 9, orders 6, auth 2. (search had none.)"
fail "Expected: payments 9 / orders 6 / auth 2. Got: $(answers answer.txt | tr '\n' '/')"
