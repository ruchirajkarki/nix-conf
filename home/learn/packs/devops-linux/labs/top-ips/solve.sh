#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
awk '{print $1}' access.log | sort | uniq -c | sort -nr | head -3 | awk '{print $2}' > answer.txt
