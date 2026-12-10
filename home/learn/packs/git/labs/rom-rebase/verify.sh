#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
git merge-base --is-ancestor origin/main HEAD 2>/dev/null && [ -f teammate.txt ] || fail "feat/ui does not contain the fetched origin/main yet (teammate.txt missing)"
subj=$(git log -1 --pretty=%s)
[ "$subj" = "feat: ui button" ] || fail "Expected your 'feat: ui button' commit on top, got '$subj'"
[ "$(git rev-list --merges --count HEAD)" = 0 ] || fail "History has a merge commit - rebase instead of merging"
pass "feat/ui rebased onto the fetched origin/main!"
