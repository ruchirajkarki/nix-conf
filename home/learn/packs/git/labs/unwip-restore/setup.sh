#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
isolate_git
init_repo repo
commit_file repo app.txt $'v1\n' "chore: init"
commit_file repo draft.txt $'work in progress\n' "WIP"
