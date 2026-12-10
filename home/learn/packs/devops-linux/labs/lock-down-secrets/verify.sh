#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -n "$(find secret.env -perm 600)" ] || fail "secret.env is $(ls -l secret.env | cut -c1-10); it should be -rw------- (600)"
[ -x deploy.sh ] || fail "deploy.sh still can't be executed by its owner"
[ "$(./deploy.sh)" = deployed ] || fail "deploy.sh runs but its output changed"
pass "secret.env is 600 and deploy.sh is executable."
