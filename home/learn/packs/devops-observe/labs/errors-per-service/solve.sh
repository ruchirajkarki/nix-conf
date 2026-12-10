#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
jq -r 'select(.level == "error") | .service' app.log | sort | uniq -c | sort -nr | awk '{print $2, $1}' > answer.txt
