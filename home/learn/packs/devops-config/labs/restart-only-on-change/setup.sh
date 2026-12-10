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
cat > work/site.yml <<'Y'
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

    - name: Restart app
      ansible.builtin.shell: echo restarted >> "{{ playbook_dir }}/restarts.log"
Y
