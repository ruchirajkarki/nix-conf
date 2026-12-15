# Plain nixpkgs CLI tools shared between hosts. On macOS they are installed
# system-wide (modules/packages.nix); on Linux hosts through home-manager
# (home/linux.nix). Tools with a home-manager `programs.*` module live in home/.
pkgs:
with pkgs; {
  # Everywhere.
  base = [
    curl
    wget
    tree
    jq
    yq-go
    ripgrep
    fd
    fastfetch # system info banner; neofetch was removed from nixpkgs (unmaintained upstream)
    xz
    zstd
    git-extras
  ];

  # GNU variants, deliberately shadowing the BSD tools macOS ships. Linux
  # already has them.
  gnu = [
    gnused
    gnutar
    gawk
    gnupg
  ];

  # Interactive dev boxes.
  workstation = [
    codex # OpenAI Codex CLI (freebuff is npm-only, see home/node.nix)
    uv # runs MCP servers via uvx
  ];

  # Servers.
  server = [
    uv
  ];
}
