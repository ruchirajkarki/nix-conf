#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir -p work/k8s
age-keygen -o work/.agekey 2>/dev/null
age-keygen -y work/.agekey > work/age.pub
cat > work/k8s/db-secret.yaml <<'Y'
apiVersion: v1
kind: Secret
metadata:
  name: db
  namespace: shop
stringData:
  username: shop
  password: Sup3r-S3cret-DB-pass
Y
