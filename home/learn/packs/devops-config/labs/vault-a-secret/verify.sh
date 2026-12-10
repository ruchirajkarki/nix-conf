#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
export PYTHONUTF8=1 ANSIBLE_NOCOLOR=1 ANSIBLE_CONFIG="$PWD/ansible.cfg"
run_pb() { ansible-playbook "$@" >"$LAB_ROOT/.pb.out" 2>&1 || fail "ansible-playbook failed:
$(grep -E 'fatal|ERROR|error' "$LAB_ROOT/.pb.out" | head -5)"; }
changed() { sed -n 's/.*changed=\([0-9]*\).*/\1/p' "$LAB_ROOT/.pb.out" | head -1; }
head -1 secrets.yml | grep -q '^\$ANSIBLE_VAULT;' || fail "secrets.yml isn't vault-encrypted yet"
grep -q 's3cret-Pa55' secrets.yml && fail "The plain password is still visible in secrets.yml"
run_pb site.yml --vault-password-file .vault-pass
[ "$(cat app/db.env)" = "DB_PASSWORD=s3cret-Pa55" ] || fail "app/db.env should contain the decrypted password"
pass "secrets.yml is encrypted, and the playbook decrypts it at run time."
