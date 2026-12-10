#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
find logs -name '*.log' -mtime +7 -delete
