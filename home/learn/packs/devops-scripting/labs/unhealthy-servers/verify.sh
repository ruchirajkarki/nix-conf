#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ "$(answers answer.txt | tr '\n' ' ')" = "web-02 worker-03 " ] && pass "web-02 and worker-03 are unhealthy."
fail "Expected web-02 then worker-03. Got: $(answers answer.txt | tr '\n' ' ')"
