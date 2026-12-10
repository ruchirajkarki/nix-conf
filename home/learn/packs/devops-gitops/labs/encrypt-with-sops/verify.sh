#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f key.txt ] || fail "Create an age key: age-keygen -o key.txt"
grep -q 'Sup3r-S3cret-DB-pass' db-secret.yaml && fail "The password is still readable in db-secret.yaml"
grep -q 'ENC\[AES256_GCM' db-secret.yaml || fail "db-secret.yaml isn't sops-encrypted"
[ "$(yq '.metadata.name' db-secret.yaml)" = db ] || fail "metadata.name should stay readable: use --encrypted-regex '^(data|stringData)$'"
pw=$(SOPS_AGE_KEY_FILE=key.txt sops -d db-secret.yaml 2>/dev/null | yq '.stringData.password') || fail "Can't decrypt with key.txt"
[ "$pw" = Sup3r-S3cret-DB-pass ] || fail "Decrypted password doesn't match"
pass "Values encrypted, metadata readable, and key.txt decrypts it."
