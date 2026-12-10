#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
docker rm -f "$LAB_PREFIX" >/dev/null 2>&1 || true
docker rmi -f "$LAB_PREFIX" >/dev/null 2>&1 || true
