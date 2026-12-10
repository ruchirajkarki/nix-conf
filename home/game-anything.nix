# Launcher for the HKUDS/Game-Anything DevOps browser games workspace
# (~/develop/devops-games). Workstation hosts only (mac-personal, work-pc-wsl).
{
  pkgs,
  lib,
  host,
  ...
}: let
  devopsGames = pkgs.writeShellScriptBin "devops-games" ''
    set -euo pipefail
    ws="$HOME/develop/devops-games"
    if [ ! -d "$ws" ] || [ ! -x "$ws/node_modules/.bin/ga" ]; then
      echo "Game-Anything workspace not found at $ws" >&2
      echo "Bootstrap on this machine with:" >&2
      echo "  git clone --depth 1 https://github.com/HKUDS/Game-Anything.git /tmp/ga && bash /tmp/ga/scripts/install.sh \"$ws\" && rm -rf /tmp/ga" >&2
      exit 1
    fi
    cd "$ws"
    case "''${1:-}" in
      ""|list|--list|-h|--help|help)
        echo "DevOps Games (HKUDS/Game-Anything) — $ws"
        echo ""
        echo "Usage:"
        echo "  devops-games <game>          Serve and play a game in your browser (e.g. edge-ops)"
        echo "  devops-games verify <game>   Run ga verify on a game"
        echo "  devops-games doctor          Check local Game-Anything runtime & hosts"
        echo "  devops-games list            Show games in $ws"
        echo ""
        echo "Games installed:"
        found=0
        for g in "$ws"/*/ga.json; do
          [ -f "$g" ] || continue
          found=1
          dir=$(basename "$(dirname "$g")")
          echo "  - $dir"
        done
        [ "$found" = 1 ] || echo "  (none yet)"
        ;;
      verify)
        shift
        exec npx --no-install ga verify "$@"
        ;;
      doctor)
        exec npx --no-install ga doctor
        ;;
      *)
        exec npx --no-install ga serve "$@"
        ;;
    esac
  '';
in {
  home.packages = lib.optional (host.profile == "workstation") devopsGames;
}
