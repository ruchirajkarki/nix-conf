# DevOps track, stage 7: infrastructure as code with OpenTofu (Terraform-compatible).
# Sources (as of 2026-12): OpenTofu docs https://opentofu.org/docs/ (language, state, modules,
# for_each, lifecycle, import), HashiCorp BSL license change announcement (2023-08-10)
# https://www.hashicorp.com/en/blog/hashicorp-adopts-business-source-license ,
# OpenTofu GA announcement (2024-01) https://opentofu.org/blog/opentofu-is-going-ga/
{
  pkgs,
  tomlPack,
  ...
}:
tomlPack ./. {
  sharedLib = ../_shared/devops-lib.sh;
  # Providers are bundled by Nix, so `tofu init` works offline (and in the build sandbox).
  labInputs = [(pkgs.opentofu.withPlugins (p: [p.hashicorp_local p.hashicorp_random p.hashicorp_null])) pkgs.python3 pkgs.jq];
}
