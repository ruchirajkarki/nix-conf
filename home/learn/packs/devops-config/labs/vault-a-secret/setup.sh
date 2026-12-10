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
printf 'db_password: "s3cret-Pa55"\n' > work/secrets.yml
printf 'learn-vault-demo-password\n' > work/.vault-pass; chmod 600 work/.vault-pass
cat > work/site.yml <<'Y'
- hosts: local
  gather_facts: false
  vars_files: [secrets.yml]
  tasks:
    - ansible.builtin.file: { path: "{{ playbook_dir }}/app", state: directory, mode: "0700" }
    - ansible.builtin.copy:
        dest: "{{ playbook_dir }}/app/db.env"
        content: "DB_PASSWORD={{ db_password }}\n"
        mode: "0600"
Y
