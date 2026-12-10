#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
sed -i.bak 's/sum by (status, user_id)/sum by (status)/' rules.yml && rm -f rules.yml.bak
