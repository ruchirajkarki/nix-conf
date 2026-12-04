{
  pkgs,
  lib,
  host,
  ...
}: {
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    withRuby = false;
    withPython3 = false;

    # Extra packages available in Neovim's PATH. Workstations only: servers
    # skip the compiler + JS tooling (~400 MB).
    extraPackages = lib.optionals (host.profile == "workstation") (with pkgs; [
      gcc
      # JavaScript / TypeScript
      prettier
      eslint_d
      typescript
      typescript-language-server
    ]);
  };

  # kickstart-based config, see ./nvim. Linked file-by-file so plugin
  # managers can still write lockfiles next to it.
  xdg.configFile."nvim" = {
    source = ./nvim;
    recursive = true;
  };
}
