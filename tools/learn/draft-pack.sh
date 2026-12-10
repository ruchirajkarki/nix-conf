#!/usr/bin/env bash
# Build a draft `learn` pack from the working tree and run `learn check` on it,
# without a full home-manager rebuild.
#
#   tools/learn/draft-pack.sh <pack-id> [out-dir] [--strict]
#
# Evaluates home/learn/packs/<id> against this host's home-manager config,
# writes <out-dir>/<id>/{pack.json,labs/}, then checks it. Try it with:
#   LEARN_PACKS_DIR=<out-dir> learn <id>
# Lab tools come from the pack's labInputs (after your own PATH, as in `learn`).
set -euo pipefail

id=${1:?usage: draft-pack.sh <pack-id> [out-dir]}
out=${2:-${TMPDIR:-/tmp}/learn-draft}
repo=$(cd "$(dirname "$0")/../.." && pwd)
pack="$repo/home/learn/packs/$id"
[ -f "$pack/default.nix" ] || { echo "no pack at $pack/default.nix" >&2; exit 1; }

if [ "$(uname -s)" = Darwin ]; then
  cfg="darwinConfigurations.\"${LEARN_HOST:-Ruchis-MacBook-Air}\".config.home-manager.users.\"$(id -un)\""
else
  cfg="homeConfigurations.\"${LEARN_HM_TARGET:-$(id -un)@$(hostname)}\".config"
fi

# Same tools as the real build: build the pack's labInputs and put them on PATH.
inputs=$(nix --extra-experimental-features 'nix-command flakes' build --no-link --print-out-paths --impure --expr "
  let
    flake = builtins.getFlake \"git+file://$repo\";
    config = flake.$cfg;
    pkgs = flake.inputs.nixpkgs.legacyPackages.\${builtins.currentSystem};
    lib = pkgs.lib;
    p = import $pack { inherit config pkgs lib; tomlPack = _: extra: extra; };
  in pkgs.buildEnv { name = \"learn-draft-inputs\"; paths = p.labInputs or []; }")
export PATH="$PATH:$inputs/bin"

rm -rf "${out:?}/$id"
mkdir -p "$out/$id"
nix --extra-experimental-features 'nix-command flakes' eval --json --impure --expr "
  let
    flake = builtins.getFlake \"git+file://$repo\";
    config = flake.$cfg;
    pkgs = flake.inputs.nixpkgs.legacyPackages.\${builtins.currentSystem};
    lib = pkgs.lib;
    tomlPack = dir: extra:
      lib.importTOML (dir + "/pack.toml")
      // lib.optionalAttrs (builtins.pathExists (dir + "/labs")) { labs = dir + "/labs"; }
      // lib.optionalAttrs (builtins.pathExists (dir + "/lessons")) { lessons = dir + "/lessons"; }
      // extra;
    p = import $pack { inherit config pkgs lib tomlPack; };
  in {
    id = \"$id\";
    inherit (p) title layers items;
    description = p.description or \"\";
    track = p.track or \"\";
    stage = p.stage or 0;
    generated_by = \"draft-pack.sh\";
    shared_lib = if p ? sharedLib then toString p.sharedLib else null;
  }" > "$out/$id/pack.json"
if [ -d "$pack/labs" ]; then
  cp -R "$pack/labs" "$out/$id/labs"
  shared=$(sed -n 's/.*"shared_lib":"\([^"]*\)".*/\1/p' "$out/$id/pack.json")
  [ -n "$shared" ] && [ ! -e "$out/$id/labs/_lib.sh" ] && cp "$shared" "$out/$id/labs/_lib.sh"
fi
[ -d "$pack/lessons" ] && cp -R "$pack/lessons" "$out/$id/lessons"

# Pass --strict (or any learn check flag) after the out-dir to require live labs.
learn check "${@:3}" "$out/$id"
echo "Draft ready: LEARN_PACKS_DIR=$out learn $id"
