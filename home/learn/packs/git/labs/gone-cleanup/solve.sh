#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
git fetch -q --prune
git branch -q -d merged-old
