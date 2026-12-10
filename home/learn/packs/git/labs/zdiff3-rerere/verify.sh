#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -z "$(git ls-files -u)" ] || fail "config.json still has an unresolved conflict - edit it, then git add it"
[ -f "$(git rev-parse --git-dir)/MERGE_HEAD" ] && fail "Merge still in progress - run git ci --no-edit after staging"
grep -qE '^(<<<<<<<|\|\|\|\|\|\|\||=======|>>>>>>>)' config.json && fail "Conflict markers are still in config.json"
pass "Conflict resolved, recorded by rerere, and committed!"
