#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f work/runaway.pid ] && kill -9 "$(cat work/runaway.pid)" 2>/dev/null || true
