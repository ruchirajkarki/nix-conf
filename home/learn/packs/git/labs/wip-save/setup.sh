#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
isolate_git
init_repo repo
commit_file repo app.txt $'v1\n' "chore: init"
printf 'v1\nhalf-written code\n' > repo/app.txt
printf 'todo notes\n' > repo/draft.txt
