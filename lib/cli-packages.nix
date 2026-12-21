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
    codex # OpenAI Codex CLI (freebuff is npm-only, see home/freebuff.nix)
    opencode # OpenCode CLI (also shadows the broken Windows Volta shim in WSL)
    uv # runs MCP servers via uvx
  ];

  # Servers.
  server = [
    uv
  ];
}
