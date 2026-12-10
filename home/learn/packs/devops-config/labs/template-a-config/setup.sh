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
mkdir -p work/templates
printf 'app_port: 8080\nbackends:\n  - 10.0.1.11\n  - 10.0.1.12\n  - 10.0.1.13\n' > work/vars.yml
cat > work/site.yml <<'Y'
- hosts: local
  gather_facts: false
  vars_files: [vars.yml]
  tasks:
    - name: Render upstream config
      ansible.builtin.template:
        src: templates/upstream.conf.j2
        dest: "{{ playbook_dir }}/upstream.conf"
        mode: "0644"
Y
