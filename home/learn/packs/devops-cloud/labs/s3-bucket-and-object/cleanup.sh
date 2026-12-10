#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
aws s3 rb "s3://$LAB_PREFIX" --force >/dev/null 2>&1 || true
