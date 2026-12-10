#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
branches=$(git branch --format='%(refname:short)')
grep -qx active-feat <<<"$branches" || fail "active-feat was deleted - only gone branches should go!"
grep -qx merged-old <<<"$branches" && fail "merged-old still exists; branches: $(echo $branches)"
pass "merged-old pruned while active-feat stayed intact!"
