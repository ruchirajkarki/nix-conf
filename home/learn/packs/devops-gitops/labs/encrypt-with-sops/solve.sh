#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
age-keygen -o key.txt 2>/dev/null
pub=$(age-keygen -y key.txt)
sops -e -i --age "$pub" --encrypted-regex '^(data|stringData)$' db-secret.yaml
