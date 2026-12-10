# ~/.ssh/config with one alias per Tailscale host in hosts.nix, so
# `ssh ktm` means `ssh subash@ktm` (and `ssh racknerd-ktm` works too).
#
# Written as a real 0600 file on activation, not a home-manager store symlink,
# and never touches keys, known_hosts or anything else in ~/.ssh. Hand-written
# hosts belong in ~/.ssh/config.local, which is Included first, so its entries
# win over the generated ones. An unmanaged ~/.ssh/config found on the first
# deploy is moved to config.local (or to config.pre-nix.<time> if that exists).
# The file is rewritten whole every deploy, so repeated deploys never duplicate.
{
  lib,
  pkgs,
  ...
}: let
  hosts = import ../hosts.nix;
  marker = "# Managed by nix-conf (home/ssh.nix). Edit ~/.ssh/config.local instead.";

  hostBlock = machineId: h: ''
    Host ${h.tailscaleName} ${machineId}
        HostName ${h.tailscaleName}
        User ${h.username}
  '';

  sshConfig = pkgs.writeText "ssh-config" ''
    ${marker}
    Include ~/.ssh/config.local

    ${lib.concatStringsSep "\n" (lib.mapAttrsToList hostBlock
        (lib.filterAttrs (_: h: h ? tailscaleName) hosts))}'';
in {
  home.activation.sshConfig = lib.hm.dag.entryAfter ["writeBoundary"] ''
    ssh_dir="$HOME/.ssh"
    run mkdir -p "$ssh_dir"
    run chmod 700 "$ssh_dir"
    if [ -e "$ssh_dir/config" ] && ! ${pkgs.gnugrep}/bin/grep -qxF ${lib.escapeShellArg marker} "$ssh_dir/config"; then
      if [ -e "$ssh_dir/config.local" ]; then
        run mv "$ssh_dir/config" "$ssh_dir/config.pre-nix.$(date +%Y%m%d%H%M%S)"
      else
        run mv "$ssh_dir/config" "$ssh_dir/config.local"
      fi
    fi
    [ -e "$ssh_dir/config.local" ] || run touch "$ssh_dir/config.local"
    run chmod 600 "$ssh_dir/config.local"
    run install -m 600 ${sshConfig} "$ssh_dir/config"
  '';
}
