# Why configuration management

OpenTofu (stage 7) creates servers. Something still has to make each one *useful*: install packages,
create users, write config files, start services, and keep all of that consistent across 2, 20 or
2,000 machines. Shell scripts over SSH work for one box, but they're rarely idempotent and they
drift. **Configuration management** tools declare the desired state and converge every server to it.

## Ansible's model

- **Agentless.** Ansible connects over **SSH**, pushes small Python programs (modules), runs them,
  and removes them. The targets only need SSH and Python. Compare Puppet and Chef, which run an agent
  on every server.
- **YAML playbooks.** Readable lists of tasks.
- **Idempotent modules.** `ansible.builtin.package: name=nginx state=present` does nothing if nginx is
  already installed, and reports **ok** instead of **changed**.

```sh
ansible all -i inventory.ini -m ping              # can I reach and run Python everywhere?
ansible web -i inventory.ini -a 'uptime'          # ad-hoc: one command on a group
ansible-playbook -i inventory.ini site.yml        # converge everything to the declared state
```

## Inventory: which machines

```ini
[web]
gorkha ansible_user=subash
ktm    ansible_user=subash

[db]
db-01 ansible_host=10.0.1.20

[all:vars]
ansible_python_interpreter=/usr/bin/python3
```

Groups (`web`, `db`) let one playbook target the right machines. Variables can live in the inventory,
in `group_vars/<group>.yml`, or in `host_vars/<host>.yml`.

## Ansible or a script? Ansible or Nix?

- Ansible over Bash: idempotency, parallel runs over many hosts, `--check --diff` dry runs, and
  readable reports (`ok=12 changed=1`).
- Ansible over Nix: it works on any existing Linux box without converting it, and it's what most
  companies run. Nix is stronger at exact reproducibility, which is why your own machines use it.
  Expect to see Ansible at work.

---

**Drill:** the Concepts, Inventory and Commands categories.
**Next:** playbooks.
