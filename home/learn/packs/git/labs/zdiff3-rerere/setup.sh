#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
isolate_git
init_repo repo
commit_file repo config.json $'{\n  "port": 3000,\n  "env": "dev"\n}\n' "chore: init config"
git -C repo switch -q -c feat/prod
commit_file repo config.json $'{\n  "port": 8080,\n  "env": "prod"\n}\n' "feat: prod env"
git -C repo switch -q main
commit_file repo config.json $'{\n  "port": 9090,\n  "env": "dev"\n}\n' "chore: bump port"
git -C repo merge -q feat/prod >/dev/null 2>&1 || true
