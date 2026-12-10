#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
printf '{\n  "port": 9090,\n  "env": "prod"\n}\n' > config.json
git add config.json
git commit -q --no-edit
