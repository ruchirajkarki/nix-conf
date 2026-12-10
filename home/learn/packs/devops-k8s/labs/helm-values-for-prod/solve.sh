#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > prod-values.yaml <<'Y'
replicaCount: 3
image:
  tag: 1.27.3-alpine
service:
  type: ClusterIP
  port: 8080
Y
