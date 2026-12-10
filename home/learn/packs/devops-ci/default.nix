# DevOps track, stage 6: CI/CD with GitHub Actions and safe deployment strategies.
# Sources (as of 2026-12): GitHub Actions docs https://docs.github.com/en/actions
# (workflow syntax, security hardening incl. pinning actions to a full commit SHA, OIDC, environments),
# actionlint https://github.com/rhysd/actionlint , action versions looked up 2026-12-10:
# actions/checkout v7.0.1, actions/setup-node v7.2.0, actions/cache v6.1.0,
# actions/upload-artifact v7.0.2, aws-actions/configure-aws-credentials v6.3.2.
{
  pkgs,
  tomlPack,
  ...
}:
tomlPack ./. {
  sharedLib = ../_shared/devops-lib.sh;
  labInputs = with pkgs; [actionlint shellcheck yq-go python3 git];
}
