#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir -p work/logs/app work/logs/nginx
for f in app/app-1.log app/app-2.log nginx/access-old.log; do echo old > "work/logs/$f"; touch -t 202001010000 "work/logs/$f"; done
for f in app/app-today.log nginx/access.log; do echo new > "work/logs/$f"; done
echo keep > work/logs/app/notes.txt; touch -t 202001010000 work/logs/app/notes.txt
