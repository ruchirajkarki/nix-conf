#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
export PYTHONUTF8=1 ANSIBLE_NOCOLOR=1 ANSIBLE_CONFIG="$PWD/ansible.cfg"
ansible-vault encrypt secrets.yml --vault-password-file .vault-pass >/dev/null 2>&1
