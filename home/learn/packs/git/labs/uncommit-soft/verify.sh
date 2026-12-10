#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
subj=$(git log -1 --pretty=%s)
cached=$(git diff --cached --name-only)
[ "$subj" = "chore: init" ] && grep -qx feature.txt <<<"$cached" && pass "Commit undone and feature.txt is still staged!"
fail "Expected HEAD='chore: init' with feature.txt staged; got HEAD='$subj', staged='$cached'"
