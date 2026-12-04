{host, ...}: {
  # Machine identity for the second-brain vault (Home Repo). Agents resolve the
  # machine from `.machine.json`, then SECOND_BRAIN_MACHINE (see
  # docs/agents/machines.md in the vault). Declared here because home-manager
  # owns the zsh startup files, so the vault's setup_vault_env.py cannot append
  # its block to them.
  home.sessionVariables = {
    OBSIDIAN_VAULT_PATH = host.vaultPath;
    SECOND_BRAIN_MACHINE = host.machineId;
    DISABLE_TELEMETRY = "1";
  };
}
