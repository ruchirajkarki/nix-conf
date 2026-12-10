# Playbooks, templates and handlers

```yaml
# site.yml
- name: Web servers
  hosts: web
  become: true                       # sudo on the target
  vars:
    app_port: 8080
    backends: [10.0.1.11, 10.0.1.12]

  tasks:
    - name: Install nginx
      ansible.builtin.package:
        name: nginx
        state: present

    - name: Site config from template
      ansible.builtin.template:
        src: templates/site.conf.j2
        dest: /etc/nginx/conf.d/site.conf
        mode: "0644"
      notify: Reload nginx           # only if this task CHANGED something

    - name: nginx running and enabled
      ansible.builtin.service:
        name: nginx
        state: started
        enabled: true

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
```

## Templates (Jinja2)

```jinja
# templates/site.conf.j2
upstream app {
{% for b in backends %}
  server {{ b }}:{{ app_port }};
{% endfor %}
}
server {
  listen 80;
  server_name {{ inventory_hostname }};
  location / { proxy_pass http://app; }
}
```

`{{ var }}` inserts a value, and `{% for %}` / `{% if %}` add logic. Filters help too:
`{{ port | default(80) }}`, `{{ name | upper }}`.

## Handlers: restart only when needed

A handler runs **once, at the end of the play, and only if a task that notifies it reported
changed**. Run the playbook twice: the first run writes the config and reloads nginx; the second
changes nothing and reloads nothing. That second run is how you prove the playbook is idempotent.

## Reading the recap

```
PLAY RECAP
gorkha : ok=4  changed=1  unreachable=0  failed=0  skipped=0
```

On a second run, `changed` should be **0**. If a task changes every time (a `shell:` command, for
example), make it idempotent: use a proper module, or add `creates:` or `changed_when:`.

## Dry runs

`ansible-playbook site.yml --check --diff` shows what *would* change, with file diffs, and changes
nothing. Run it before touching production.

---

**Drill:** the Playbooks, Modules and Templates categories.
**Labs:** `first-playbook`, `template-a-config`, `restart-only-on-change`.
