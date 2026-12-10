#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
git commit -q --fixup "$(git log --format=%h --grep='^feat: api$' -n 1)"
