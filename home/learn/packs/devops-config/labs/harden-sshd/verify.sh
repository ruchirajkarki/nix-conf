#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
export PYTHONUTF8=1 ANSIBLE_NOCOLOR=1 ANSIBLE_CONFIG="$PWD/ansible.cfg"
run_pb() { ansible-playbook "$@" >"$LAB_ROOT/.pb.out" 2>&1 || fail "ansible-playbook failed:
$(grep -E 'fatal|ERROR|error' "$LAB_ROOT/.pb.out" | head -5)"; }
changed() { sed -n 's/.*changed=\([0-9]*\).*/\1/p' "$LAB_ROOT/.pb.out" | head -1; }
[ -f site.yml ] || fail "Create site.yml"
cp sshd_config "$LAB_ROOT/.orig"
run_pb site.yml
run_pb site.yml
[ "$(changed)" = 0 ] || fail "Second run reported changed=$(changed)"
[ "$(grep -c '^PasswordAuthentication ' sshd_config)" = 1 ] && grep -qx 'PasswordAuthentication no' sshd_config || fail "Want exactly one line: PasswordAuthentication no"
[ "$(grep -c '^#*PermitRootLogin' sshd_config)" = 1 ] && grep -qx 'PermitRootLogin no' sshd_config || fail "Want exactly one PermitRootLogin line (the commented one replaced): PermitRootLogin no"
for l in 'Port 22' 'PubkeyAuthentication yes' 'UsePAM yes'; do grep -qx "$l" sshd_config || fail "'$l' was changed or removed"; done
pass "sshd_config hardened, other lines untouched, idempotent."
