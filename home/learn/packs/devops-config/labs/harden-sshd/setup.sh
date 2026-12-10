#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir -p work
cat > work/inventory.ini <<'I'
[local]
localhost ansible_connection=local ansible_python_interpreter="{{ ansible_playbook_python }}"
I
cat > work/ansible.cfg <<'C'
[defaults]
inventory = inventory.ini
retry_files_enabled = false
nocows = true
C
cat > work/sshd_config <<'S'
Port 22
#PermitRootLogin prohibit-password
PasswordAuthentication yes
PubkeyAuthentication yes
UsePAM yes
S
