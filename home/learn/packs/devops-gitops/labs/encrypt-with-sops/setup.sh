#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
cat > work/db-secret.yaml <<'Y'
apiVersion: v1
kind: Secret
metadata:
  name: db
  namespace: shop
stringData:
  username: shop
  password: Sup3r-S3cret-DB-pass
Y
