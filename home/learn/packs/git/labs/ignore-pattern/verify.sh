#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f .gitignore ] || fail ".gitignore does not exist yet"
grep -q secrets.local .gitignore || fail "secrets.local is not in .gitignore"
git status --porcelain | grep -q "?? secrets.local" && fail "secrets.local still shows as untracked"
pass "secrets.local is ignored!"
