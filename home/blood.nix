{
  pkgs,
  lib,
  ...
}: let
  # Blood (https://blood-lang.org/, https://github.com/anomalyco/blood).
  # Prebuilt official release toolchain (blood, blood-dev, std-store/) unpacked
  # into $out/libexec/blood so std-store/ stays adjacent to the resolved binary.
  version = "0.0.25";

  sources = {
    x86_64-linux = {
      name = "linux-x86_64";
      hash = "sha256-DF6Qh37aKhdFANvgLzezWwxedxp+YJGbPrQstRf9foQ=";
    };
    aarch64-linux = {
      name = "linux-arm64";
      hash = "sha256-aKDdCfQ4buijnEEghX4BX8lK+hgwypg0G7eg+ylLIkk=";
    };
    aarch64-darwin = {
      name = "macos-arm64";
      hash = "sha256-1IDxPIBaEagpKX/V3MnLDO9x+8u6yuh3Jd0+2qvb5WY=";
    };
  };

  system = pkgs.stdenv.hostPlatform.system;
  srcInfo = sources.${system} or (throw "Unsupported system for blood: ${system}");

  blood = pkgs.stdenvNoCC.mkDerivation {
    pname = "blood";
    inherit version;

    src = pkgs.fetchurl {
      url = "https://github.com/anomalyco/blood/releases/download/v${version}/blood-${version}-${srcInfo.name}.tar.gz";
      inherit (srcInfo) hash;
    };

    dontUnpack = true;
    dontConfigure = true;
    dontBuild = true;

    installPhase = ''
      runHook preInstall

      mkdir -p "$out/libexec/blood" "$out/bin"
      tar -xzf "$src" -C "$out/libexec/blood"
      chmod +x "$out/libexec/blood/blood"
      if [ -f "$out/libexec/blood/blood-dev" ]; then
        chmod +x "$out/libexec/blood/blood-dev"
        ln -s ../libexec/blood/blood-dev "$out/bin/blood-dev"
      fi
      ln -s ../libexec/blood/blood "$out/bin/blood"

      runHook postInstall
    '';

    meta = {
      description = "A stupidly fast language for building anything";
      homepage = "https://blood-lang.org";
      mainProgram = "blood";
    };
  };
in {
  home.packages =
    [
      blood
    ]
    # Linux requires Clang 16+ to link Blood binaries; macOS uses Xcode CLT.
    ++ lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.clang;
}
