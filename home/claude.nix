{
  pkgs,
  lib,
  config,
  ...
}: let
  nodejs = pkgs.nodejs_22;
  claudePrefix = "${config.xdg.dataHome}/claude";
in {
  # Claude Code CLI (`claude`) on every host, installed via npm so it tracks
  # upstream releases across macOS and Linux.
  home.sessionPath = ["${claudePrefix}/bin"];

  home.activation.install-claude = lib.hm.dag.entryAfter ["writeBoundary"] ''
    mkdir -p ${claudePrefix}
    PATH="${nodejs}/bin:$PATH" ${nodejs}/bin/npm install -g --prefix ${claudePrefix} @anthropic-ai/claude-code@latest \
      || echo "warning: npm install of @anthropic-ai/claude-code failed; keeping the previous install" >&2
  '';
}
