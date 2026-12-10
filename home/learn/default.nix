# `learn`: terminal trainer for commands, shortcuts, settings and concepts,
# one pack per topic. Engine source: tools/learn. Packs: ./packs/<id>/default.nix,
# each a function { config, pkgs, lib, ... } -> { title, description, layers,
# items, track ? "", stage ? 0, labs ? null, lessons ? null, labInputs ? [] }.
# Content-heavy packs keep title/layers/items in pack.toml (see tomlPack).
# `sharedLib` (a path) is installed as labs/_lib.sh when the pack has none;
# the devops-* packs share packs/_shared/devops-lib.sh this way.
# The `learn-pack` skill in the second-brain vault documents how to add a pack.
{
  config,
  pkgs,
  lib,
  host,
  ...
}: let
  engine = pkgs.buildGoModule {
    pname = "learn";
    version = "0.3.0";
    src = ../../tools/learn;
    vendorHash = "sha256-JGQ/UHaGj8t8G/stfcTTnGtifw8ZfbxCzByzH5METyo=";
    nativeCheckInputs = [pkgs.bash];
  };

  # A pack whose catalog lives in <dir>/pack.toml, with optional labs/ and
  # lessons/ beside it. `extra` adds labInputs (and can override anything).
  tomlPack = dir: extra:
    lib.importTOML (dir + "/pack.toml")
    // lib.optionalAttrs (builtins.pathExists (dir + "/labs")) {labs = dir + "/labs";}
    // lib.optionalAttrs (builtins.pathExists (dir + "/lessons")) {lessons = dir + "/lessons";}
    // extra;

  args = {inherit config pkgs lib tomlPack;};

  # Register new packs here.
  packs = {
    git = import ./packs/git args;

    # DevOps track, stages 0-13 (see packs/devops/lessons/02-the-roadmap.md).
    devops = import ./packs/devops args;
    devops-linux = import ./packs/devops-linux args;
    devops-net = import ./packs/devops-net args;
    devops-scripting = import ./packs/devops-scripting args;
    devops-web = import ./packs/devops-web args;
    devops-containers = import ./packs/devops-containers args;
    devops-ci = import ./packs/devops-ci args;
    devops-iac = import ./packs/devops-iac args;
    devops-config = import ./packs/devops-config args;
    devops-k8s = import ./packs/devops-k8s args;
    devops-observe = import ./packs/devops-observe args;
    devops-gitops = import ./packs/devops-gitops args;
    devops-cloud = import ./packs/devops-cloud args;
    devops-sre = import ./packs/devops-sre args;
  };

  # Build one pack directory and fail the build if `learn check` finds
  # catalog problems or a lab whose setup/verify/solve scripts disagree.
  # LEARN_OFFLINE=1: labs that require docker/k8s/floci/network are skipped
  # here; prove them on a real host with `learn <id> check --strict`.
  buildPack = id: p: let
    json = pkgs.writeText "learn-pack-${id}.json" (builtins.toJSON {
      inherit id;
      inherit (p) title layers items;
      description = p.description or "";
      track = p.track or "";
      stage = p.stage or 0;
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
        ${lib.optionalString (p ? sharedLib) "[ -e $dir/labs/_lib.sh ] || cp ${p.sharedLib} $dir/labs/_lib.sh"}
      ''}
      ${lib.optionalString ((p.lessons or null) != null) ''
        cp -r ${p.lessons} $dir/lessons
      ''}
      export HOME=$TMPDIR LEARN_OFFLINE=1
      export ANSIBLE_REMOTE_TEMP=$TMPDIR/.ansible-tmp ANSIBLE_LOCAL_TEMP=$TMPDIR/.ansible-tmp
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
    # Lab tools go on the end of PATH so the learner's own tools win.
    makeWrapper ${engine}/bin/learn $out/bin/learn \
      --suffix LEARN_PACKS_DIR : ${packsDir} \
      --suffix PATH : ${labPath}
    makeWrapper $out/bin/learn $out/bin/glearn --add-flags git
    ln -s glearn $out/bin/git-learn
  '';

  # The floci AWS emulator (home/floci.nix) runs on the host with flociListen;
  # everyone else reaches it over Tailscale.
  hosts = import ../../hosts.nix;
  flociHost = lib.findFirst (h: h ? flociListen) null (lib.attrValues hosts);
  flociEndpoint =
    if host ? flociListen
    then "http://127.0.0.1:4566"
    else if flociHost != null
    then "http://${flociHost.tailscaleName}.tailc74ba3.ts.net:4566"
    else "http://127.0.0.1:4566";
in {
  home.packages = [learn];
  home.sessionVariables.FLOCI_ENDPOINT = flociEndpoint;
}
