# Machine registry for every host this flake configures. Mirrors
# docs/agents/machines.md in the second-brain vault; `machineId` matches its
# `machine_id` column so SECOND_BRAIN_MACHINE stays consistent everywhere.
#
# kind:
#   darwin - full nix-darwin system + home-manager (macOS)
#   home   - standalone home-manager on an existing Linux OS (Ubuntu), plus
#            system-manager for root daemons (Tailscale; Docker on servers).
#            apt, UFW and sshd stay outside Nix.
# profile:
#   workstation - interactive dev box: agent CLIs, npm-installed tools
#   server      - lean: shell + core CLI tools, plus Docker Engine and pm2
#                 (system/docker.nix, home/pm2.nix) when not WSL
# dockerEngine (optional, default false): Docker Engine (system/docker.nix) plus
#   Portainer (system/portainer.nix) on a non-server host; work-pc-wsl uses it
#   instead of Docker Desktop's WSL integration.
# signCommits (optional, default false): SSH-sign commits and tags in personal
#   GitHub repos (home/git.nix).
# tailscaleName: the host's Tailscale MagicDNS name; home/ssh.nix turns it into
#   an `ssh <tailscaleName>` alias (user = username) on every host.
# flociListen (optional): run the floci AWS emulator here (home/floci.nix),
#   published on these addresses. Exactly one host sets it; every host's
#   FLOCI_ENDPOINT points at it (see flociEndpoint in home/learn/default.nix).
{
  mac-personal = {
    kind = "darwin";
    system = "aarch64-darwin";
    hostname = "Ruchis-MacBook-Air";
    username = "ruchirajkarki";
    useremail = "ruchirajkarki@icloud.com";
    gitName = "ruchirajkarki";
    gitEmail = "ruchirajkarki@gmail.com";
    profile = "workstation";
    vaultPath = "/Users/ruchirajkarki/Documents/second-brain";
    wsl = false;
    tailscaleName = "mac";
  };

  # WSL2 Ubuntu 24.04 on the GameMano work PC (Windows hostname is shared).
  work-pc-wsl = {
    kind = "home";
    system = "x86_64-linux";
    hostname = "DESKTOP-B2GRB3G";
    username = "ruchirajkarki";
    useremail = "ruchi.karki@gamemano.in";
    gitName = "Ruchi Raj Karki";
    gitEmail = "ruchi.karki@gamemano.in";
    profile = "workstation";
    vaultPath = "/home/ruchirajkarki/second-brain";
    wsl = true;
    tailscaleName = "wsl";
    dockerEngine = true;
    signCommits = true;
  };

  # C-Servers Helsinki VPS, runs the Pasale production Docker stack.
  gorkha-vps = {
    kind = "home";
    system = "x86_64-linux";
    hostname = "gorkha";
    username = "subash";
    useremail = "ruchirajkarki@gmail.com";
    gitName = "ruchirajkarki";
    gitEmail = "ruchirajkarki@gmail.com";
    profile = "server";
    vaultPath = "/home/subash/second-brain";
    wsl = false;
    tailscaleName = "gorkha";
  };

  # RackNerd Los Angeles KVM.
  racknerd-ktm = {
    kind = "home";
    system = "x86_64-linux";
    hostname = "ktm";
    username = "subash";
    useremail = "ruchirajkarki@gmail.com";
    gitName = "ruchirajkarki";
    gitEmail = "ruchirajkarki@gmail.com";
    profile = "server";
    vaultPath = "/home/subash/second-brain";
    wsl = false;
    tailscaleName = "ktm";
    # Loopback + Tailscale IP only: never the public IP (198.44.18.204), since
    # floci's API is unauthenticated and Docker-published ports bypass UFW.
    flociListen = ["127.0.0.1" "100.92.150.113"];
  };
}
