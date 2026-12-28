{
  description = "Nix for macOS + Linux (home-manager) multi-host configuration";

  nixConfig = {
    substituters = [
      "https://cache.nixos.org"
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    darwin = {
      url = "github:lnl7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Override nix-homebrew's own brew pin with a current release: formulae in
    # homebrew-core track the latest brew DSL (e.g. node's `overwrite:` keyword
    # broke `brew postinstall node` on 6.0.x, 2026-12-13).
    brew-src = {
      url = "github:Homebrew/brew/7.0.21";
      flake = false;
    };

    # System level (root daemons, /etc) on non-NixOS Linux hosts.
    system-manager = {
      url = "github:numtide/system-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # nvm is a sourced shell function, not a binary, so nixpkgs doesn't
    # package it. Pin the upstream release instead; bump the tag to upgrade.
    nvm-src = {
      url = "github:nvm-sh/nvm/v0.41.0";
      flake = false;
    };

    # Supervised self-updating node wrapper (`nix/freenet-node.sh`) from the
    # pinned Freenet release tag. Combined with the signed release tarballs in
    # `home/freenet.nix` so low-RAM VPSes don't compile 579 Rust crates.
    freenet-src = {
      url = "github:freenet/freenet-core/v1.0.0";
      flake = false;
    };

    # Pinned to upstream main as of 2026-11-27 (brew 7.x support). Earlier pin
    # 60623ec existed because newer revisions broke `brew bundle` with brew
    # 6.0.14 (HOMEBREW_ORIGINAL_BREW_FILE); re-check that if deploys fail.
    nix-homebrew = {
      url = "github:zhaofengli/nix-homebrew/b279e781fbfede43b2b20e7278cf3c5312ca3301";
      inputs.brew-src.follows = "brew-src";
    };
  };

  outputs = inputs @ {
    nixpkgs,
    darwin,
    home-manager,
    nix-homebrew,
    system-manager,
    ...
  }: let
    inherit (nixpkgs) lib;

    # Attribute names are second-brain machine ids; expose them as `machineId`.
    hosts = lib.mapAttrs (machineId: h: h // {inherit machineId;}) (import ./hosts.nix);

    # Every module (system and home-manager) can destructure `username`,
    # `useremail`, `hostname`, `host` (the full hosts.nix entry) and any flake
    # input from its arguments.
    argsFor = host:
      inputs
      // {
        inherit host;
        inherit (host) username useremail hostname;
      };

    isVps = host: host.kind == "home" && host.profile == "server" && !host.wsl;

    mkDarwin = host: let
      specialArgs = argsFor host;
    in
      darwin.lib.darwinSystem {
        inherit (host) system;
        inherit specialArgs;
        modules = [
          ./modules/nix-core.nix
          ./modules/system.nix
          ./modules/packages.nix
          ./modules/homebrew.nix
          ./modules/host-users.nix

          nix-homebrew.darwinModules.nix-homebrew

          home-manager.darwinModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = specialArgs;
              users.${host.username} = {
                imports = [
                  ./home
                  ./home/colima.nix
                ];
              };
            };
          }
        ];
      };

    mkHome = host:
      home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs {
          inherit (host) system;
          config.allowUnfree = true;
        };
        extraSpecialArgs = argsFor host;
        modules =
          [
            ./home
            ./home/linux.nix
          ]
          ++ lib.optional host.wsl ./home/wsl.nix
          # VPS servers only: pm2 (home) and Docker Engine (system/docker.nix).
          # macOS runs Docker through Colima instead.
          ++ lib.optional (isVps host) ./home/pm2.nix
          ++ lib.optional (host ? flociListen) ./home/floci.nix;
      };

    mkSystem = host:
      system-manager.lib.makeSystemConfig {
        specialArgs = argsFor host;
        modules =
          [./system]
          ++ lib.optional (isVps host || host.dockerEngine or false) ./system/docker.nix
          ++ lib.optional (host.dockerEngine or false) ./system/portainer.nix;
      };

    darwinHosts = lib.filterAttrs (_: h: h.kind == "darwin") hosts;
    homeHosts = lib.filterAttrs (_: h: h.kind == "home") hosts;

    systems = ["aarch64-darwin" "x86_64-linux" "aarch64-linux"];
  in {
    darwinConfigurations =
      lib.mapAttrs' (_: h: lib.nameValuePair h.hostname (mkDarwin h)) darwinHosts;

    # Named `<user>@<hostname>` so `home-manager switch --flake .` picks the
    # right one automatically on each machine.
    homeConfigurations =
      lib.mapAttrs' (_: h: lib.nameValuePair "${h.username}@${h.hostname}" (mkHome h)) homeHosts;

    # System level for the same Linux hosts, keyed by hostname:
    # `sudo nix run .#system-manager -- switch --flake .`
    systemConfigs =
      lib.mapAttrs' (_: h: lib.nameValuePair h.hostname (mkSystem h)) homeHosts;

    # `nix run .#home-manager -- switch --flake .` bootstraps a Linux host
    # without a separately installed home-manager.
    packages = lib.genAttrs (lib.filter (lib.hasSuffix "linux") systems) (system: {
      home-manager = home-manager.packages.${system}.home-manager;
      system-manager = system-manager.packages.${system}.default;
    });

    formatter = lib.genAttrs systems (system: nixpkgs.legacyPackages.${system}.alejandra);
  };
}
