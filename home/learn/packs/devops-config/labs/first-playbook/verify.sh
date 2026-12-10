#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
export PYTHONUTF8=1 ANSIBLE_NOCOLOR=1 ANSIBLE_CONFIG="$PWD/ansible.cfg"
run_pb() { ansible-playbook "$@" >"$LAB_ROOT/.pb.out" 2>&1 || fail "ansible-playbook failed:
$(grep -E 'fatal|ERROR|error' "$LAB_ROOT/.pb.out" | head -5)"; }
changed() { sed -n 's/.*changed=\([0-9]*\).*/\1/p' "$LAB_ROOT/.pb.out" | head -1; }
[ -f site.yml ] || fail "Create site.yml"
run_pb site.yml
[ "$(cat app/motd 2>/dev/null)" = "welcome to the shop" ] || fail "app/motd should contain: welcome to the shop"
[ -n "$(find app -maxdepth 0 -perm 755)" ] || fail "app/ should be mode 0755"
run_pb site.yml
[ "$(changed)" = 0 ] || fail "The second run reported changed=$(changed); every task should be idempotent"
pass "Playbook converges, and the second run reports changed=0."
