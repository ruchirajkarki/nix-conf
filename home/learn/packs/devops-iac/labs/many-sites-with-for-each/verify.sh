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
for s in shop:8080 blog:8081 api:8082; do
  n=${s%%:*}; p=${s##*:}
  in_state "local_file.site[\"$n\"]" || fail "local_file.site[\"$n\"] isn't in the state: one resource named site with for_each = var.sites"
  [ "$(cat "sites/$n.conf" 2>/dev/null)" = "port=$p" ] || fail "sites/$n.conf should contain port=$p"
done
[ "$(tofu state list | grep -c '^local_file\.')" = 3 ] || fail "Expected exactly 3 local_file instances, all from local_file.site"
clean_plan
pass "One resource, three instances keyed by name."
