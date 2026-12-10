#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
(cd work 2>/dev/null && docker compose -p "$LAB_PREFIX" down -v --rmi local >/dev/null 2>&1) || true
