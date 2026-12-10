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
[ -d modules/site ] || fail "Create the module folder modules/site/"
grep -qs 'variable "name"' modules/site/*.tf && grep -qs 'variable "port"' modules/site/*.tf || fail "The module needs variables name and port"
st=$(tofu state list 2>/dev/null || true)
grep -q '^module\.shop\.' <<<"$st" || fail "module.shop isn't applied"
grep -q '^module\.blog\.' <<<"$st" || fail "module.blog isn't applied"
[ "$(cat sites/shop.conf 2>/dev/null)" = port=8080 ] && [ "$(cat sites/blog.conf 2>/dev/null)" = port=8081 ] || fail "Expected sites/shop.conf (port=8080) and sites/blog.conf (port=8081) in the root folder"
o=$(tofu output -raw shop_path 2>/dev/null) || fail "Add output shop_path = module.shop.path"
case "$o" in *sites/shop.conf) ;; *) fail "shop_path is '$o'";; esac
clean_plan
pass "One module, called twice, with outputs flowing up."
