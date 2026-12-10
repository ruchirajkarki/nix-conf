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
grep -q 'variable "env"' *.tf || fail "Declare variable \"env\""
[ "$(cat prod.conf 2>/dev/null)" = "env=prod" ] || fail "prod.conf should exist with env=prod (apply with -var-file=prod.tfvars)"
o=$(tofu output -raw config_path 2>/dev/null) || fail "Add an output named config_path"
case "$o" in *prod.conf) ;; *) fail "config_path is '$o'; it should point at prod.conf";; esac
clean_plan -var-file=prod.tfvars
pass "env is a variable, prod.tfvars applied, and config_path = $o."
