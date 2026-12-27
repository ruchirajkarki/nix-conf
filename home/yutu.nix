{
  pkgs,
  lib,
  config,
  ...
}: let
  nodejs = pkgs.nodejs_22;
  yutuPrefix = "${config.xdg.dataHome}/yutu";
in {
  # YouTube Studio / Data API v3 CLI & MCP server (`yutu`, https://github.com/eat-pray-ai/yutu).
  # Not in nixpkgs, so track npm like the other npm-distributed CLIs (home/t3.nix, home/freebuff.nix).
  home.sessionPath = ["${yutuPrefix}/bin"];

  home.activation.install-yutu = lib.hm.dag.entryAfter ["writeBoundary"] ''
    mkdir -p ${yutuPrefix}
    PATH="${nodejs}/bin:$PATH" ${nodejs}/bin/npm install -g --prefix ${yutuPrefix} @eat-pray-ai/yutu@latest \
      || echo "warning: npm install of @eat-pray-ai/yutu@latest failed; keeping the previous install" >&2
  '';
}
