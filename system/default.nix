{
  host,
  lib,
  ...
}: {
  # System level for Linux hosts (Ubuntu), applied with numtide system-manager.
  # Only what home-manager can't do (root daemons, /etc) belongs here; the
  # rest of the OS (apt, Docker, UFW, sshd) stays with Ubuntu.
  imports =
    [
      ./tailscale.nix
      ./sudo-path.nix
    ]
    # users.nix declares the `subash` account, which only the VPS hosts have.
    ++ lib.optional (host.username == "subash") ./users.nix;

  nixpkgs.hostPlatform = host.system;
}
