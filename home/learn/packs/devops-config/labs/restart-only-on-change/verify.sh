#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
export PYTHONUTF8=1 ANSIBLE_NOCOLOR=1 ANSIBLE_CONFIG="$PWD/ansible.cfg"
run_pb() { ansible-playbook "$@" >"$LAB_ROOT/.pb.out" 2>&1 || fail "ansible-playbook failed:
$(grep -E 'fatal|ERROR|error' "$LAB_ROOT/.pb.out" | head -5)"; }
changed() { sed -n 's/.*changed=\([0-9]*\).*/\1/p' "$LAB_ROOT/.pb.out" | head -1; }
rm -f app.conf restarts.log
run_pb site.yml; run_pb site.yml
n=$(wc -l < restarts.log 2>/dev/null | tr -d ' '); n=${n:-0}
[ "$n" = 1 ] || fail "After 2 runs with no config change, restarts.log has $n line(s); want 1 (only the first run changed app.conf)"
[ "$(changed)" = 0 ] || fail "The second run reported changed=$(changed); a shell task always counts as changed - make it a handler"
run_pb site.yml -e app_workers=8
[ "$(wc -l < restarts.log | tr -d ' ')" = 2 ] || fail "Changing app_workers should trigger exactly one more restart"
pass "The app restarts only when its config changes."
