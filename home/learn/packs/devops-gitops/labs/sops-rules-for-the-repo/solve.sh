#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
printf 'creation_rules:\n  - path_regex: k8s/.*\\.yaml$\n    encrypted_regex: ^(data|stringData)$\n    age: %s\n' "$(cat age.pub)" > .sops.yaml
sops -e -i k8s/db-secret.yaml
