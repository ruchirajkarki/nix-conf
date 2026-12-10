#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
export TF_IN_AUTOMATION=1
planck() { tofu plan -detailed-exitcode -no-color -input=false -lock=false "$@" >"$LAB_ROOT/.plan" 2>&1; }
clean_plan() {
  planck "$@"; rc=$?
  [ $rc = 0 ] && return 0
  [ $rc = 2 ] && fail "tofu plan still wants changes - run tofu apply:
$(grep -E '^  [#+~-]' "$LAB_ROOT/.plan" | head -8)"
  fail "tofu plan errors:
$(tail -8 "$LAB_ROOT/.plan")"
}
in_state() { local st; st=$(tofu state list 2>/dev/null) || return 1; grep -qxF "$1" <<<"$st"; }
[ -d .terraform ] || fail "Run tofu init first"
grep -q 'workers=8' main.tf || fail "Change the code: main.tf should say workers=8 (and the hand edit should be gone)"
[ "$(cat app.conf)" = "workers=8" ] || fail "app.conf is: $(tr '\n' ' ' < app.conf). Apply so it matches main.tf."
clean_plan
pass "Drift removed, and workers=8 went through code + apply."
