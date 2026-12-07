{
  pkgs,
  username,
  ...
}: {
  # Portainer CE web UI (https://localhost:9443) for hosts with
  # `dockerEngine = true` (work-pc-wsl). Needs system/docker.nix; data lives in
  # the portainer_data volume.
  users.groups.docker.members = [username];

  systemd.services.portainer = {
    description = "Portainer CE (Docker web UI)";
    wantedBy = ["multi-user.target"];
    requires = ["docker.service"];
    after = ["docker.service"];
    serviceConfig = {
      ExecStartPre = "-${pkgs.docker_29}/bin/docker rm -f portainer";
      ExecStart = "${pkgs.docker_29}/bin/docker run --rm --name portainer -p 9443:9443 -v /run/docker.sock:/var/run/docker.sock -v portainer_data:/data portainer/portainer-ce:lts";
      ExecStop = "${pkgs.docker_29}/bin/docker stop portainer";
      Restart = "always";
      RestartSec = 5;
      TimeoutStartSec = 0;
    };
  };
}
