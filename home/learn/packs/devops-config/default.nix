# DevOps track, stage 8: configuration management with Ansible.
# Sources (as of 2026-12): Ansible docs https://docs.ansible.com/ (inventory, playbooks, handlers,
# templating with Jinja2, roles, variable precedence, ansible-vault, check mode),
# ansible.builtin module index https://docs.ansible.com/ansible/latest/collections/ansible/builtin/
{
  pkgs,
  tomlPack,
  ...
}:
tomlPack ./. {
  sharedLib = ../_shared/devops-lib.sh;
  labInputs = with pkgs; [ansible python3];
}
