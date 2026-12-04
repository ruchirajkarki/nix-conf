{pkgs, ...}: let
  tailscale = pkgs.tailscale;
in {
  # Tailscale daemon as a system service, modelled on the NixOS
  # services.tailscale module (system-manager has no tailscale module).
  #
  # The state path is the same one Tailscale's apt package uses, so a host
  # migrating from apt keeps its node identity, keys and `tailscale up` prefs
  # (--ssh, exit node, ...). Drop-ins in /etc/systemd/system/tailscaled.service.d/
  # (e.g. gorkha's UDP GRO override) keep applying. One-time login is still
  # `sudo tailscale up` by hand.
  environment.systemPackages = [tailscale];

  systemd.services.tailscaled = {
    description = "Tailscale node agent";
    documentation = ["https://tailscale.com/kb/"];
    wantedBy = ["multi-user.target"];
    wants = ["network-pre.target"];
    after = [
      "network-pre.target"
      "NetworkManager.service"
      "systemd-resolved.service"
    ];
    # tailscaled shells out to these to configure routes, firewall and DNS.
    path = with pkgs; [
      iproute2
      iptables
      procps
      getent
      kmod
    ];
    serviceConfig = {
      Type = "notify";
      ExecStart = "${tailscale}/bin/tailscaled --state=/var/lib/tailscale/tailscaled.state --socket=/run/tailscale/tailscaled.sock --port=41641";
      ExecStopPost = "${tailscale}/bin/tailscaled --cleanup";
      Restart = "on-failure";
      RuntimeDirectory = "tailscale";
      RuntimeDirectoryMode = "0755";
      StateDirectory = "tailscale";
      StateDirectoryMode = "0700";
      CacheDirectory = "tailscale";
      CacheDirectoryMode = "0750";
    };
  };
}
