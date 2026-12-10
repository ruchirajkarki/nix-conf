#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
subj=$(git log -1 --pretty=%s)
st=$(git status --porcelain)
[ "$subj" = "WIP" ] && [ -z "$st" ] && pass "Clean working tree and HEAD commit is WIP!"
fail "Expected HEAD subject WIP and a clean tree; got subject='$subj', status='$st'"
