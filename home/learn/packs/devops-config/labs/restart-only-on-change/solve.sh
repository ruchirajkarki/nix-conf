#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > site.yml <<'Y'
- hosts: local
  gather_facts: false
  vars:
    app_workers: 4
  tasks:
    - name: App config
      ansible.builtin.copy:
        dest: "{{ playbook_dir }}/app.conf"
        content: "workers={{ app_workers }}\n"
        mode: "0644"
      notify: Restart app

  handlers:
    - name: Restart app
      ansible.builtin.shell: echo restarted >> "{{ playbook_dir }}/restarts.log"
Y
