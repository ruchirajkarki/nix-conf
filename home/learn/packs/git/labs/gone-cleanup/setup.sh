#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
isolate_git
init_bare origin.git
init_repo repo
commit_file repo README.md $'# repo\n' "chore: init"
cd repo
git remote add origin ../origin.git
git push -q -u origin main
git checkout -q -b merged-old
git push -q -u origin merged-old
git checkout -q -b active-feat
git push -q -u origin active-feat
git checkout -q main
git push -q origin --delete merged-old
