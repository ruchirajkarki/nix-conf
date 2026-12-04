{
  config,
  lib,
  nvm-src,
  ...
}: let
  # nvm's script comes read-only from the Nix store (pinned by the `nvm-src`
  # flake input); the Node versions it installs live in a writable NVM_DIR.
  nvmDir = "${config.home.homeDirectory}/.nvm";
in {
  home.sessionVariables.NVM_DIR = nvmDir;

  home.activation.nvm-dir = lib.hm.dag.entryAfter ["writeBoundary"] ''
    mkdir -p ${nvmDir}
  '';

  programs.zsh.initContent = ''
    # nvm (https://github.com/nvm-sh/nvm). `--no-use` keeps shell startup fast
    # and leaves the Nix Node (home/node.nix) as the default `node` until a
    # project asks for another version.
    source ${nvm-src}/nvm.sh --no-use
    autoload -U +X bashcompinit && bashcompinit
    source ${nvm-src}/bash_completion

    # Switch Node automatically when entering a directory with an .nvmrc;
    # go back to the Nix Node when leaving it.
    _nvm_auto_use() {
      local nvmrc
      nvmrc="$(nvm_find_nvmrc)"
      if [[ -n "$nvmrc" ]]; then
        local wanted
        wanted="$(nvm version "$(<"$nvmrc")")"
        if [[ "$wanted" == "N/A" ]]; then
          print -P "%F{yellow}nvm: $(<"$nvmrc") from $nvmrc is not installed; run 'nvm install'%f"
        elif [[ "$wanted" != "$(nvm version current)" ]]; then
          nvm use --silent
        fi
      elif [[ -n "''${NVM_BIN-}" ]]; then
        nvm deactivate >/dev/null
      fi
    }
    autoload -U add-zsh-hook
    add-zsh-hook chpwd _nvm_auto_use
    _nvm_auto_use
  '';
}
