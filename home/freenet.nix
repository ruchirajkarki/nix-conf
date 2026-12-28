{
  pkgs,
  config,
  freenet-src,
  ...
}: let
  # Freenet (https://freenet.org/, v1.0.0).
  # nixpkgs' `pkgs.freenet` is the unrelated Java Hyphanet (0.7.5), and the
  # upstream flake builds 579 Rust derivations from source with no binary cache.
  # Instead, seed from the official v1.0.0 release binary (verified by
  # SHA256SUMS.txt) and supervise it with upstream's `nix/freenet-node.sh`,
  # which copies `freenet` into `~/.local/state/freenet/bin/freenet` so the
  # node owns it and auto-updates in place.
  #
  # Do NOT put `freenet-seed` on PATH directly: running `/nix/store/.../freenet`
  # makes `current_exe()` read-only, so self-updates fail. Adding the writable
  # state bin dir to `sessionPath` exposes the self-updating `freenet` CLI
  # after `freenet-node` seeds on first launch.
  version = "1.0.0";

  freenetSources = {
    x86_64-linux = {
      name = "x86_64-unknown-linux-musl";
      hash = "sha256-xLfRvaK1/Ab8AbvqmiR8cLv2SxPH6kTfgdVXN3B3r/w=";
    };
    aarch64-linux = {
      name = "aarch64-unknown-linux-musl";
      hash = "sha256-wlNUFVgTZozimirviEv6B4eDR9rk7646Gyy24fEu7c0=";
    };
    aarch64-darwin = {
      name = "aarch64-apple-darwin";
      hash = "sha256-JRx6CjFh/qhqespar13j/NK0PhHqfJE5mImsNolLYXk=";
    };
    x86_64-darwin = {
      name = "x86_64-apple-darwin";
      hash = "sha256-d4SzLzS4M1kk6ClMejum61oA+qTfz1OIF6WAcOlnrQ0=";
    };
  };

  fdevSources = {
    x86_64-linux = {
      name = "x86_64-unknown-linux-musl";
      hash = "sha256-Dmqw4Y9s6tXbSXAB+KrW9ROT9j4kHKzfhXQA7mZZiI8=";
    };
    aarch64-linux = {
      name = "aarch64-unknown-linux-musl";
      hash = "sha256-N15cSllz86XHMPOuQz2vbLxtwuCqd7/hd6qfxfHG5e0=";
    };
    aarch64-darwin = {
      name = "aarch64-apple-darwin";
      hash = "sha256-Vfx6mh6NQy1Rn1AYu39bRwpevv2Cf3F8YAilUF7zuy0=";
    };
    x86_64-darwin = {
      name = "x86_64-apple-darwin";
      hash = "sha256-ButFugSSuY4fpUM8QBYr/WnqDTeXZvCk3SNcPykYWk8=";
    };
  };

  system = pkgs.stdenv.hostPlatform.system;
  freenetSrc = freenetSources.${system};
  fdevSrc = fdevSources.${system};

  freenet-seed = pkgs.stdenvNoCC.mkDerivation {
    pname = "freenet-seed";
    inherit version;
    src = pkgs.fetchurl {
      url = "https://github.com/freenet/freenet-core/releases/download/v${version}/freenet-${freenetSrc.name}.tar.gz";
      inherit (freenetSrc) hash;
    };
    dontUnpack = true;
    dontConfigure = true;
    dontBuild = true;
    installPhase = ''
      tar -xzf "$src"
      install -Dm755 freenet "$out/bin/freenet"
    '';
  };

  freenet-node = pkgs.writeShellApplication {
    name = "freenet-node";
    runtimeInputs = [pkgs.coreutils];
    text = ''
      FREENET_NIX_SEED_BINARY="${freenet-seed}/bin/freenet"
      ${builtins.readFile "${freenet-src}/nix/freenet-node.sh"}
    '';
    meta = {
      description = "Supervised, self-updating Freenet node";
      homepage = "https://freenet.org/";
      license = pkgs.lib.licenses.agpl3Only;
      mainProgram = "freenet-node";
    };
  };

  fdev = pkgs.stdenvNoCC.mkDerivation {
    pname = "fdev";
    inherit version;
    src = pkgs.fetchurl {
      url = "https://github.com/freenet/freenet-core/releases/download/v${version}/fdev-${fdevSrc.name}.tar.gz";
      inherit (fdevSrc) hash;
    };
    dontUnpack = true;
    dontConfigure = true;
    dontBuild = true;
    installPhase = ''
      tar -xzf "$src"
      install -Dm755 fdev "$out/bin/fdev"
    '';
    meta = {
      description = "Freenet developer CLI for building and publishing contracts";
      homepage = "https://freenet.org/";
      license = pkgs.lib.licenses.agpl3Only;
      mainProgram = "fdev";
    };
  };
in {
  home.packages = [
    freenet-node
    fdev
  ];

  # Exposes the seeded, self-updating `freenet` binary once `freenet-node` has
  # run at least once.
  home.sessionPath = [
    "${config.xdg.stateHome}/freenet/bin"
  ];
}
