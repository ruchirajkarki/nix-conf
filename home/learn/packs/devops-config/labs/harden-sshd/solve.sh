#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > site.yml <<'Y'
- hosts: local
  gather_facts: false
  tasks:
    - name: Harden sshd
      ansible.builtin.lineinfile:
        path: "{{ playbook_dir }}/sshd_config"
        regexp: "^#?{{ item.key }}\\b"
        line: "{{ item.key }} {{ item.value }}"
      loop:
        - { key: PasswordAuthentication, value: "no" }
        - { key: PermitRootLogin, value: "no" }
Y
