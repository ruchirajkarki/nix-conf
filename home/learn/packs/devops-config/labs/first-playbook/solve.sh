#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
export PYTHONUTF8=1 ANSIBLE_NOCOLOR=1 ANSIBLE_CONFIG="$PWD/ansible.cfg"
cat > site.yml <<'Y'
- hosts: local
  gather_facts: false
  tasks:
    - name: App directory
      ansible.builtin.file:
        path: "{{ playbook_dir }}/app"
        state: directory
        mode: "0755"
    - name: Message of the day
      ansible.builtin.copy:
        dest: "{{ playbook_dir }}/app/motd"
        content: "welcome to the shop\n"
        mode: "0644"
Y
