{
  pkgs,
  host,
  ...
}: let
  cli = import ../lib/cli-packages.nix pkgs;
in {
  # Standalone home-manager on an existing Linux OS (Ubuntu). macOS gets these
  # tools system-wide from modules/packages.nix instead.
  home.packages =
    [pkgs.gnumake] # drives this repo's Makefile; macOS ships its own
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
}
