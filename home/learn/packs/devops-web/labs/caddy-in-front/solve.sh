#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
printf 'http://:%s {\n\treverse_proxy 127.0.0.1:%s\n}\n' "$(cat PORT)" "$(cat BACKEND)" > Caddyfile
