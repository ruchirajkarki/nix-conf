# Machine registry for every host this flake configures. Mirrors
# docs/agents/machines.md in the second-brain vault; `machineId` matches its
# `machine_id` column so SECOND_BRAIN_MACHINE stays consistent everywhere.
#
# kind:
#   darwin - full nix-darwin system + home-manager (macOS)
#   home   - standalone home-manager on an existing Linux OS (Ubuntu); the OS
#            itself (apt, Docker, UFW, Tailscale, sshd) stays outside Nix.
# profile:
#   workstation - interactive dev box: agent CLIs, npm-installed tools
#   server      - lean: shell + core CLI tools only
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
  };
}
