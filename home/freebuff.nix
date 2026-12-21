{
  pkgs,
  lib,
  config,
  ...
}: let
  nodejs = pkgs.nodejs_22;
  freebuffPrefix = "${config.xdg.dataHome}/freebuff";
in {
  # Freebuff coding agent CLI (`freebuff`, https://freebuff.com) on every host,
  # servers included. It is npm-only (no nixpkgs package), so track npm like the
  # other agent CLIs (home/claude.nix, home/t3.nix).
  home.sessionPath = ["${freebuffPrefix}/bin"];

  home.activation.install-freebuff = lib.hm.dag.entryAfter ["writeBoundary"] ''
    mkdir -p ${freebuffPrefix}
    PATH="${nodejs}/bin:$PATH" ${nodejs}/bin/npm install -g --prefix ${freebuffPrefix} freebuff@latest \
      || echo "warning: npm install of freebuff@latest failed; keeping the previous install" >&2
  '';
}
