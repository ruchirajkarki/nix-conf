#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
export PYTHONUTF8=1 ANSIBLE_NOCOLOR=1 ANSIBLE_CONFIG="$PWD/ansible.cfg"
run_pb() { ansible-playbook "$@" >"$LAB_ROOT/.pb.out" 2>&1 || fail "ansible-playbook failed:
$(grep -E 'fatal|ERROR|error' "$LAB_ROOT/.pb.out" | head -5)"; }
changed() { sed -n 's/.*changed=\([0-9]*\).*/\1/p' "$LAB_ROOT/.pb.out" | head -1; }
[ -f templates/upstream.conf.j2 ] || fail "Write templates/upstream.conf.j2"
run_pb site.yml
want=$(printf 'upstream app {\n  server 10.0.1.11:8080;\n  server 10.0.1.12:8080;\n  server 10.0.1.13:8080;\n}')
got=$(sed -e 's/[[:space:]]*$//' -e '/^$/d' upstream.conf)
[ "$got" = "$want" ] || fail "upstream.conf is:
$got
want:
$want"
run_pb site.yml -e app_port=9090 -e '{"backends": ["10.9.9.9"]}'
grep -q 'server 10.9.9.9:9090;' upstream.conf || fail "The template should use the variables, not hardcoded values"
run_pb site.yml
pass "The template renders one server line per backend from the variables."
