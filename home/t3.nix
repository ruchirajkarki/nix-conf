{
  pkgs,
  lib,
  config,
  ...
}: let
  nodejs = pkgs.nodejs_22;
  t3Prefix = "${config.xdg.dataHome}/t3";
in {
  # T3 Code CLI/server (`t3`) on every host. Upstream's npm package downloads
  # the self-contained release binary; nixpkgs' `t3code` lags far behind
  # (0.1.8 vs 0.1.13 as of 2026-12-04), so track npm like the other agent CLIs.
  # The macOS desktop app is the `t3-code@nightly` cask (modules/homebrew.nix);
  # on WSL the Windows desktop app also ships its own runtime in ~/.t3/wsl-runtime.
  # Long-running servers (gorkha's t3code.service) stay a system unit.
  home.sessionPath = ["${t3Prefix}/bin"];

  home.activation.install-t3 = lib.hm.dag.entryAfter ["writeBoundary"] ''
    mkdir -p ${t3Prefix}
    PATH="${nodejs}/bin:$PATH" ${nodejs}/bin/npm install -g --prefix ${t3Prefix} t3@latest \
      || echo "warning: npm install of t3@latest failed; keeping the previous install" >&2
  '';
}
