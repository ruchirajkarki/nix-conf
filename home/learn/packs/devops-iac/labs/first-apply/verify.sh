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
in_state local_file.motd || fail "local_file.motd isn't in the state yet: run tofu apply"
[ "$(cat motd.txt 2>/dev/null)" = "managed by tofu" ] || fail "motd.txt should contain exactly: managed by tofu"
clean_plan
pass "Applied: local_file.motd exists, and a second plan shows no changes."
