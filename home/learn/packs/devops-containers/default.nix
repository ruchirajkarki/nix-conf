# DevOps track, stage 5: containers with Docker and Compose.
# Sources (as of 2026-12): Docker docs https://docs.docker.com/ (Dockerfile reference,
# build best practices https://docs.docker.com/build/building/best-practices/ , multi-stage builds,
# Compose file reference https://docs.docker.com/reference/compose-file/), OCI specs https://opencontainers.org/ ,
# hadolint rules https://github.com/hadolint/hadolint#rules
{
  pkgs,
  tomlPack,
  ...
}:
tomlPack ./. {
  sharedLib = ../_shared/devops-lib.sh;
  # The Docker CLI and daemon come from the host (colima, system-manager), not here.
  labInputs = with pkgs; [hadolint python3 curl jq];
}
