# DevOps track, stage 9: Kubernetes.
# Sources (as of 2026-12): Kubernetes docs https://kubernetes.io/docs/ (concepts: workloads,
# services, configuration, probes, resource management, RBAC; kubectl reference and debugging
# tasks https://kubernetes.io/docs/tasks/debug/), kind https://kind.sigs.k8s.io/ ,
# Helm https://helm.sh/docs/ , Kustomize https://kubectl.docs.kubernetes.io/references/kustomize/
{
  pkgs,
  tomlPack,
  ...
}:
tomlPack ./. {
  sharedLib = ../_shared/devops-lib.sh;
  labInputs = with pkgs; [kubectl kustomize kubernetes-helm kind yq-go python3];
}
