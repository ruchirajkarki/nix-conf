#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
subj=$(git log -1 --pretty=%s)
[ "$subj" = "fixup! feat: api" ] && pass "Created 'fixup! feat: api' targeting the right commit!"
fail "Expected HEAD subject 'fixup! feat: api', got '$subj'"
