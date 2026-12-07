{pkgs, ...}: let
  # Docker Engine on the VPS servers (profile = "server") and on hosts with
  # `dockerEngine = true` (work-pc-wsl, see portainer.nix), modelled on the
  # NixOS virtualisation.docker module (system-manager has no docker module).
  # macOS uses Colima instead (home/colima.nix + modules/packages.nix).
  #
  # Paths match Docker's apt packages (/var/lib/docker, /var/lib/containerd,
  # /run/containerd/containerd.sock, /run/docker.sock), so a host migrating
  # from docker-ce keeps its images, volumes and containers. Units installed
  # here live in /etc/systemd/system and so take precedence over the apt units
  # in /usr/lib/systemd/system; remove the apt packages once the switch works.
  docker = pkgs.docker_29; # bundles the compose and buildx CLI plugins
  containerd = pkgs.containerd;
  runc = pkgs.runc;

  # The CRI plugin is only for Kubernetes; docker-ce's containerd.io ships the
  # same setting.
  containerdConfig = pkgs.writeText "containerd-config.toml" ''
    version = 3
    disabled_plugins = ["io.containerd.cri.v1.images", "io.containerd.cri.v1.runtime", "io.containerd.grpc.v1.cri"]
  '';
in {
  environment.systemPackages = [docker containerd runc];

  # Members of `docker` can use the socket without sudo.
  users.groups.docker = {};

  # Scripts, timers and the GitHub runner call `docker` by name with systemd's
  # default PATH, which doesn't include /run/system-manager/sw/bin; apt used to
  # provide /usr/bin/docker.
  systemd.tmpfiles.rules = [
    "L+ /usr/local/bin/docker - - - - /run/system-manager/sw/bin/docker"
  ];

  systemd.services.containerd = {
    description = "containerd container runtime";
    documentation = ["https://containerd.io"];
    wantedBy = ["multi-user.target"];
    after = ["network.target" "local-fs.target" "dbus.service"];
    path = [containerd runc pkgs.iptables];
    serviceConfig = {
      ExecStartPre = "-${pkgs.kmod}/bin/modprobe overlay";
      ExecStart = "${containerd}/bin/containerd --config ${containerdConfig}";
      Type = "notify";
      Delegate = "yes";
      KillMode = "process";
      Restart = "always";
      RestartSec = 5;
      LimitNPROC = "infinity";
      LimitCORE = "infinity";
      TasksMax = "infinity";
      OOMScoreAdjust = -999;
    };
  };

  systemd.sockets.docker = {
    description = "Docker Socket for the API";
    wantedBy = ["sockets.target"];
    socketConfig = {
      ListenStream = "/run/docker.sock";
      SocketMode = "0660";
      SocketUser = "root";
      SocketGroup = "docker";
    };
  };

  systemd.services.docker = {
    description = "Docker Application Container Engine";
    documentation = ["https://docs.docker.com"];
    wantedBy = ["multi-user.target"];
    after = ["network-online.target" "docker.socket" "containerd.service" "time-set.target"];
    wants = ["network-online.target" "containerd.service"];
    requires = ["docker.socket"];
    path = [
      docker
      containerd
      runc
      pkgs.iptables
      pkgs.iproute2
      pkgs.kmod
      # Ubuntu enables AppArmor; dockerd loads its docker-default profile on
      # start and every `docker run` fails without the parser on PATH.
      pkgs.apparmor-parser
      pkgs.procps
      pkgs.util-linux
      pkgs.xz
      pkgs.gzip
      pkgs.git
      pkgs.e2fsprogs
    ];
    startLimitIntervalSec = 60;
    startLimitBurst = 3;
    serviceConfig = {
      Type = "notify";
      ExecStart = "${docker}/bin/dockerd -H fd:// --containerd=/run/containerd/containerd.sock";
      ExecReload = "${pkgs.procps}/bin/kill -s HUP $MAINPID";
      TimeoutStartSec = 0;
      TimeoutStopSec = "2min";
      Restart = "always";
      RestartSec = 2;
      LimitNPROC = "infinity";
      LimitCORE = "infinity";
      TasksMax = "infinity";
      Delegate = "yes";
      KillMode = "process";
      OOMScoreAdjust = -500;
    };
  };
}
