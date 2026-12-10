#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
jq -r '.servers[] | select(.healthy == false) | .name' servers.json > answer.txt
