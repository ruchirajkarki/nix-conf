{
  pkgs,
  lib,
  config,
  host,
  ...
}: let
  zsh = config.programs.zsh.package;
  cli = import ../lib/cli-packages.nix pkgs;
in {
  # Standalone home-manager on an existing Linux OS (Ubuntu). macOS gets these
  # tools system-wide from modules/packages.nix instead.
  home.packages =
    [
      pkgs.gnumake # drives this repo's Makefile; macOS ships its own
      pkgs.tailscale # CLI on the user PATH; the daemon is system/tailscale.nix
      pkgs.ghostty.terminfo # xterm-ghostty entry for SSH sessions from Ghostty
    ]
    ++ cli.base
    ++ (
      if host.profile == "workstation"
      then cli.workstation
      else cli.server
    );

  # Lets home-manager integrate with a non-NixOS distro (XDG_DATA_DIRS, locale
  # archive, etc.).
  targets.genericLinux = {
    enable = true;
    # Headless VPSes and WSL have no use for the Nix GPU driver stack
    # (mesa + llvm, ~800 MB).
    gpu.enable = false;
  };

  # Nix-built ncurses (and so the Nix zsh's line editor) only searches its own
  # store path, not the distro's terminfo dirs. Without this, an SSH session
  # from Ghostty (TERM=xterm-ghostty) gets no cursor capabilities and zle
  # redraws garbage ("clear" echoes as "clearleeaar"). genericLinux only sets
  # this for systemd user units, not shells.
  home.sessionVariables.TERMINFO_DIRS = lib.concatStringsSep ":" [
    "${config.home.profileDirectory}/share/terminfo"
    "/etc/terminfo"
    "/lib/terminfo"
    "/usr/share/terminfo"
  ];

  # Terminals that launch the distro's /usr/bin/zsh (instead of the login shell)
  # can't load Nix-built zsh modules such as fzf-tab's: glibc mismatch
  # ("GLIBC_ABI_DT_X86_64_PLT not found"). Hand interactive shells over to the
  # Nix zsh before any plugin loads. Keeps login-ness; scripts and `zsh -c`
  # are left alone.
  programs.zsh.initContent = lib.mkOrder 100 ''
    if [[ -o interactive && -z "''${ZSH_EXECUTION_STRING-}" && "$ZSH_VERSION" != "${zsh.version}" && -x ${zsh}/bin/zsh ]]; then
      if [[ -o login ]]; then exec ${zsh}/bin/zsh -l; else exec ${zsh}/bin/zsh; fi
    fi
  '';
}
