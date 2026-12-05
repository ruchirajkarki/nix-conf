{pkgs, ...}: let
  cli = import ../lib/cli-packages.nix pkgs;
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

      # editor - Cursor under its own name. Homebrew renamed the cask to
      # grok-build-app, so it comes from nixpkgs (lands in /Applications/Nix Apps).
      code-cursor

      # android - adb, fastboot
      android-tools

      # cloud / AI
      oci-cli
      codex # OpenAI Codex CLI (freebuff is npm-only, see home/node.nix)
      gemini-cli
      google-cloud-sdk
      gws
      uv # runs MCP servers via uvx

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
