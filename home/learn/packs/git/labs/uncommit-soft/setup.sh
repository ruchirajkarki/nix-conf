#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
isolate_git
init_repo repo
commit_file repo README.md $'# demo\n' "chore: init"
commit_file repo feature.txt $'new feature\n' "oops: premature commit"
