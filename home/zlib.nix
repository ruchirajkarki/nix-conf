{pkgs, ...}: let
  # zlib: unofficial Z-Library CLI (https://github.com/heartleo/zlib), not in
  # nixpkgs. Pinned release binary (static Go build), verified by hash.
  # Bump `version` and the hashes deliberately; checksums.txt is on the release page.
  version = "0.0.17";
  sources = {
    x86_64-linux = {
      name = "linux_x86_64";
      hash = "sha256-wsGOyhkb7e96+WXxyyaLAJYOWVwtQ4FIE+J5jCi8tfk=";
    };
    aarch64-linux = {
      name = "linux_arm64";
      hash = "sha256-Wbm/M91K38kvXOvTWevkC1CbszzQPGopxqELCWB3ivE=";
    };
    aarch64-darwin = {
      name = "darwin_arm64";
      hash = "sha256-VzuwXDeLDafLM9ETpsR/kA9NKFoy7yHhByv68li+EM8=";
    };
    x86_64-darwin = {
      name = "darwin_x86_64";
      hash = "sha256-MPn1r9YeyXvcJtZOkkEYGxwhN8SwlxKWMcl8XudNW5c=";
    };
  };
  src = sources.${pkgs.stdenv.hostPlatform.system};
  zlib-cli = pkgs.stdenvNoCC.mkDerivation {
    pname = "zlib-cli";
    inherit version;
    src = pkgs.fetchurl {
      url = "https://github.com/heartleo/zlib/releases/download/v${version}/zlib_${version}_${src.name}.tar.gz";
      inherit (src) hash;
    };
    sourceRoot = ".";
    dontConfigure = true;
    dontBuild = true;
    installPhase = ''
      install -Dm755 zlib $out/bin/zlib
    '';
    meta.mainProgram = "zlib";
  };
in {
  home.packages = [zlib-cli];
}
