#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
kubectl delete namespace "$LAB_PREFIX" --wait=false >/dev/null 2>&1 || true
