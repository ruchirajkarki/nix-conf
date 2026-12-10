#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
for p in $(cat endpoints.txt); do
  [ "$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$(cat PORT)$p")" = 503 ] && echo "$p" > answer.txt
done
true
