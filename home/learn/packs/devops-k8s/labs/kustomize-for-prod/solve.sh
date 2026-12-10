#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir -p overlays/prod
cat > overlays/prod/kustomization.yaml <<'Y'
resources:
  - ../../base
namePrefix: prod-
labels:
  - pairs: { env: prod }
replicas:
  - name: web
    count: 4
images:
  - name: nginx
    newTag: 1.27.3-alpine
Y
