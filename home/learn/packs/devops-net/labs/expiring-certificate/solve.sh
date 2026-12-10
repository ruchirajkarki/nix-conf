#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
f=$(for c in certs/*.pem; do echo "$(openssl x509 -in "$c" -noout -checkend $((30*86400)) >/dev/null || echo soon) $c"; done | awk '$1=="soon"{print $2}' | head -1)
printf '%s\n%s\n' "$(basename "$f")" "$(openssl x509 -in "$f" -noout -subject | sed 's/.*CN *= *//')" > answer.txt
