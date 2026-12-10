#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cnt=$(git rev-list --count HEAD)
subj=$(git log -1 --pretty=%s)
files=$(git show --name-only --pretty=format: HEAD)
[ "$cnt" = 2 ] && [ "$subj" = "feat: add login" ] && grep -qx login.test.ts <<<"$files" && pass "login.test.ts folded into 'feat: add login' (still 2 commits)!"
fail "Expected 2 commits with login.test.ts in 'feat: add login'; got count=$cnt, subject='$subj'"
