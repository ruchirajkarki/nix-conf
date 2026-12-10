# DevOps track, stage 11: GitOps and secrets management.
# Sources (as of 2026-12): OpenGitOps principles https://opengitops.dev/ , Argo CD docs
# https://argo-cd.readthedocs.io/ (Application spec, automated sync, prune, selfHeal, sync options),
# Flux https://fluxcd.io/ , sops https://github.com/getsops/sops , age https://github.com/FiloSottile/age ,
# External Secrets Operator https://external-secrets.io/ , gitleaks https://github.com/gitleaks/gitleaks
{
  pkgs,
  tomlPack,
  ...
}:
tomlPack ./. {
  sharedLib = ../_shared/devops-lib.sh;
  labInputs = with pkgs; [sops age gitleaks git yq-go python3];
}
