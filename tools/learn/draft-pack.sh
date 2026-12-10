#!/usr/bin/env bash
# Build a draft `learn` pack from the working tree and run `learn check` on it,
# without a full home-manager rebuild.
#
#   tools/learn/draft-pack.sh <pack-id> [out-dir]
#
# Evaluates home/learn/packs/<id> against this host's home-manager config,
# writes <out-dir>/<id>/{pack.json,labs/}, then checks it. Try it with:
#   LEARN_PACKS_DIR=<out-dir> learn <id>
# Lab tools come from your PATH here; the real build uses the pack's labInputs.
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

rm -rf "${out:?}/$id"
mkdir -p "$out/$id"
nix --extra-experimental-features 'nix-command flakes' eval --json --impure --expr "
  let
    flake = builtins.getFlake \"git+file://$repo\";
    config = flake.$cfg;
    pkgs = flake.inputs.nixpkgs.legacyPackages.\${builtins.currentSystem};
    p = import $pack { inherit config pkgs; lib = pkgs.lib; };
  in {
    id = \"$id\";
    inherit (p) title layers items;
    description = p.description or \"\";
    generated_by = \"draft-pack.sh\";
  }" > "$out/$id/pack.json"
[ -d "$pack/labs" ] && cp -R "$pack/labs" "$out/$id/labs"

learn check "$out/$id"
echo "Draft ready: LEARN_PACKS_DIR=$out learn $id"
