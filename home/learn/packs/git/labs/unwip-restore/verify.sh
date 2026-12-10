#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f draft.txt ] || fail "draft.txt disappeared from the working tree - use a soft reset / git unwip!"
subj=$(git log -1 --pretty=%s)
[ "$subj" = "chore: init" ] && pass "HEAD restored to 'chore: init' with draft.txt intact!"
fail "Expected HEAD to be 'chore: init', got '$subj'"
