#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f .sops.yaml ] || fail "Create .sops.yaml"
grep -q 'Sup3r-S3cret-DB-pass' k8s/db-secret.yaml && fail "k8s/db-secret.yaml isn't encrypted yet"
printf 'apiVersion: v1\nkind: Secret\nmetadata:\n  name: probe\nstringData:\n  token: probe-value-123\n' > k8s/zz-probe.yaml
trap 'rm -f k8s/zz-probe.yaml' EXIT
out=$(sops -e -i k8s/zz-probe.yaml 2>&1) || fail "sops -e -i on a new k8s/ file fails with your .sops.yaml:
$out"
grep -q 'probe-value-123' k8s/zz-probe.yaml && fail "stringData wasn't encrypted by the rule"
[ "$(yq '.metadata.name' k8s/zz-probe.yaml)" = probe ] || fail "metadata.name got encrypted: set encrypted_regex to ^(data|stringData)$"
grep -q "$(cat age.pub)" k8s/zz-probe.yaml || fail "The file wasn't encrypted for the key in age.pub"
SOPS_AGE_KEY_FILE=.agekey sops -d k8s/db-secret.yaml >/dev/null 2>&1 || fail "k8s/db-secret.yaml can't be decrypted with the age.pub key pair"
pass ".sops.yaml rules work for any file in k8s/, with metadata left readable."
