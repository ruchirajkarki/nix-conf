{
  username,
  host,
  ...
}: {
  # Shared by every host. Platform-specific modules are added per host kind in
  # flake.nix: colima.nix (macOS), linux.nix (Linux), wsl.nix (WSL).
  imports = [
    ./shell.nix
    ./core.nix
    ./node.nix
    ./nvm.nix
    ./git.nix
    ./learn
    ./gh.nix
    ./starship.nix
    ./fzf-bat.nix
    ./neovim.nix
    ./ntl-acp.nix
    ./zlib.nix
    ./freenet.nix
    ./second-brain.nix
    ./t3.nix
    ./claude.nix
    ./freebuff.nix
    ./yutu.nix
    ./blood.nix
    ./ssh.nix
  ];

  home = {
    username = username;
    homeDirectory =
      if host.kind == "darwin"
      then "/Users/${username}"
      else if username == "root"
      then "/root"
      else "/home/${username}";
    stateVersion = "25.05";
  };

  programs.home-manager.enable = true;
}
