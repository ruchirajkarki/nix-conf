#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
git fetch -q origin --prune
git rebase -q origin/main
