#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
isolate_git
init_repo repo
commit_file repo README.md $'# app\n' "chore: init"
