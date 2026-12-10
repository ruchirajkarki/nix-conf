#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
isolate_git
init_repo repo
commit_file repo README.md $'# api\n' "chore: init"
commit_file repo api.go $'package api\nfunc Ok() bool { return false }\n' "feat: api"
commit_file repo README.md $'# api docs\n' "docs: readme"
printf 'package api\nfunc Ok() bool { return true }\n' > repo/api.go
git -C repo add api.go
