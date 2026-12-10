#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir -p work/.github/workflows
printf 'test:\n\t@echo ok\n' > work/Makefile
# actionlint finds workflows through the Git repository root.
git -C work init -q
