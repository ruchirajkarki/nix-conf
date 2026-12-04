{pkgs, ...}: let
  cli = import ../lib/cli-packages.nix pkgs;
  rhubarbLipSyncSrc = pkgs.fetchzip {
    url = "https://github.com/DanielSWolf/rhubarb-lip-sync/releases/download/v1.14.0/Rhubarb-Lip-Sync-1.14.0-macOS.zip";
    hash = "sha256-WqbU/yPx0/Qf5gRYdSKw4VSDNAeHSnALsRYUtwDnvrU=";
  };
in {
  # System-wide CLI tools from nixpkgs. The shared lists live in
  # lib/cli-packages.nix so Linux hosts install the same base set. Tools configured through a
  # home-manager `programs.*` module (git, gh, fzf, bat, ...) live in home/.
  environment.systemPackages =
    cli.base
    ++ cli.gnu
    ++ (with pkgs; [
      # containers
      colima
      docker-client
      docker-compose
      docker-buildx

      # android - adb, fastboot
      android-tools

      # cloud / AI
      oci-cli
      codex # OpenAI Codex CLI (freebuff is npm-only, see home/node.nix)
      gemini-cli
      google-cloud-sdk
      gws
      uv # runs MCP servers via uvx (e.g. mcp-for-blender)

      (writeShellScriptBin "rhubarb" ''exec "${rhubarbLipSyncSrc}/rhubarb" "$@"'')
      (writeShellScriptBin "install-rosetta" (builtins.readFile ../scripts/install-rosetta.sh))
      (writeShellScriptBin "uninstall-rosetta" (builtins.readFile ../scripts/uninstall-rosetta.sh))
    ]);

  fonts.packages = with pkgs; [
    nerd-fonts.hack
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    nerd-fonts.symbols-only
  ];
}
