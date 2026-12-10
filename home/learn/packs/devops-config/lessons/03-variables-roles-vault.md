# Variables, roles and secrets

## Where variables come from (and who wins)

From weakest to strongest (simplified):

1. role `defaults/main.yml`, the "sane defaults"
2. inventory and `group_vars/all.yml`
3. `group_vars/<group>.yml`
4. `host_vars/<host>.yml`
5. play `vars:` and `vars_files:`
6. `-e` / `--extra-vars` on the command line, which **always wins**

When the "wrong value" is being used, it's almost always set somewhere more specific.
`ansible-inventory --host gorkha --vars` shows a host's merged variables.

**Facts** are variables Ansible discovers on each host at the start of a play:
`ansible_facts['os_family']`, `ansible_facts['default_ipv4']['address']`,
`ansible_facts['memtotal_mb']`. Use them in `when:` conditions and templates.

## Roles: reusable units

```
roles/nginx/
├── defaults/main.yml     # nginx_port: 80
├── tasks/main.yml        # install, template, service
├── handlers/main.yml     # Reload nginx
└── templates/site.conf.j2
```

```yaml
- hosts: web
  become: true
  roles:
    - nginx
    - { role: app, app_port: 8080 }
```

Ansible Galaxy hosts community roles and collections. Read them before you run them as root.

## Secrets: ansible-vault

```sh
ansible-vault create group_vars/prod/vault.yml     # opens $EDITOR, saves encrypted
ansible-vault encrypt secrets.yml                  # encrypt an existing file
ansible-vault view secrets.yml
ansible-playbook site.yml --vault-password-file ~/.vault-pass
```

An encrypted file starts with `$ANSIBLE_VAULT;1.1;AES256` and is safe to commit. The **password**
isn't. Keep it in a password manager (your Bitwarden), never in the repo. A common convention:
`vault_db_password` in the encrypted file, referenced as `db_password: "{{ vault_db_password }}"` in
plain `vars.yml`, so `grep` still finds every variable.

Stage 11 covers sops + age, the same idea for any file format, popular with Kubernetes and GitOps.

---

**Drill:** the Variables, Reuse and Secrets categories.
**Lab:** `vault-a-secret`.
