# `learn`: terminal trainer for commands, shortcuts and settings, one pack per
# topic. Engine source: tools/learn. Packs: ./packs/<id>/default.nix, each a
# function { config, pkgs, lib } -> { title, description, layers, items,
# labs ? null, labInputs ? [] }. The `learn-pack` skill in the second-brain
# vault documents how to add a pack.
{
  config,
  pkgs,
  lib,
  ...
}: let
  engine = pkgs.buildGoModule {
    pname = "learn";
    version = "0.2.0";
    src = ../../tools/learn;
    vendorHash = "sha256-JGQ/UHaGj8t8G/stfcTTnGtifw8ZfbxCzByzH5METyo=";
    nativeCheckInputs = [pkgs.bash];
  };

  # Register new packs here.
  packs = {
    git = import ./packs/git {inherit config pkgs lib;};
  };

  # Build one pack directory and fail the build if `learn check` finds
  # catalog problems or a lab whose setup/verify/solve scripts disagree.
  buildPack = id: p: let
    json = pkgs.writeText "learn-pack-${id}.json" (builtins.toJSON {
      inherit id;
      inherit (p) title layers items;
      description = p.description or "";
      generated_by = "nix-conf home/learn/packs/${id}";
    });
  in
    pkgs.runCommand "learn-pack-${id}" {
      nativeBuildInputs = [engine pkgs.bash pkgs.coreutils] ++ (p.labInputs or []);
    } ''
      dir=$TMPDIR/${id}
      mkdir -p $dir
      cp ${json} $dir/pack.json
      ${lib.optionalString ((p.labs or null) != null) ''
        cp -r ${p.labs} $dir/labs
        chmod -R u+w $dir/labs
      ''}
      export HOME=$TMPDIR
      learn check $dir
      cp -r $dir $out
    '';

  packsDir = pkgs.linkFarm "learn-packs" (lib.mapAttrsToList (id: p: {
      name = id;
      path = buildPack id p;
    })
    packs);

  labPath = lib.makeBinPath (lib.unique (lib.concatMap (p: p.labInputs or []) (lib.attrValues packs)));

  learn = pkgs.runCommand "learn-${engine.version}" {nativeBuildInputs = [pkgs.makeWrapper];} ''
    mkdir -p $out/bin
    # Installed packs are appended, so `LEARN_PACKS_DIR=./draft learn <id>`
    # tries a draft pack (drafts shadow installed packs with the same id).
    # Lab tools go on the end of PATH so the learner's own git/aliases win.
    makeWrapper ${engine}/bin/learn $out/bin/learn \
      --suffix LEARN_PACKS_DIR : ${packsDir} \
      --suffix PATH : ${labPath}
    makeWrapper $out/bin/learn $out/bin/glearn --add-flags git
    ln -s glearn $out/bin/git-learn
  '';
in {
  home.packages = [learn];
}
