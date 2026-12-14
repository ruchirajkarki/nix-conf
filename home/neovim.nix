{
  pkgs,
  lib,
  config,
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

    # Extra packages on Neovim's PATH only.
    extraPackages = with pkgs;
      [
        # LazyVim requirements, on every host so the same config works
        # everywhere (https://www.lazyvim.org/#%EF%B8%8F-requirements).
        git
        gcc # nvim-treesitter compiles parsers
        tree-sitter # nvim-treesitter (main branch) needs the CLI
        gnumake
        unzip # Mason extracts LSP/tool downloads
        curl
        ripgrep # snacks.picker grep
        fd # snacks.picker files
        fzf
        lazygit # <leader>gg
        # Nix support (lua/plugins/nix.lua): kept out of Mason.
        nil
        alejandra
      ]
      # Workstations only: JS/TS tooling servers don't need.
      ++ lib.optionals (host.profile == "workstation") [
        prettier
        eslint_d
        typescript
      ];
  };

  # LazyVim config, see ./nvim. Linked file-by-file so lazy.nvim can still
  # write lazy-lock.json and lazyvim.json next to it.
  xdg.configFile."nvim" = {
    source = ./nvim;
    recursive = true;
  };

  # One-time cleanup of the old kickstart/vim.pack setup: its plugins and
  # lockfile would otherwise linger. Mason's installs are reused by LazyVim.
  home.activation.removeKickstartNvim = lib.hm.dag.entryAfter ["writeBoundary"] ''
    rm -rf "${config.xdg.dataHome}/nvim/site/pack/core"
    rm -f "${config.xdg.configHome}/nvim/nvim-pack-lock.json"
  '';
}
