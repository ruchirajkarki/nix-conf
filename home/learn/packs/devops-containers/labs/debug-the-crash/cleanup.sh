#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
docker rm -f "$LAB_PREFIX-api" >/dev/null 2>&1 || true
