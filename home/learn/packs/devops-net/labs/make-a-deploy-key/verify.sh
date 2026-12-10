#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f keys/deploy_key ] && [ -f keys/deploy_key.pub ] || fail "keys/deploy_key and keys/deploy_key.pub don't exist yet"
fp=$(ssh-keygen -l -f keys/deploy_key.pub)
case "$fp" in *"(ED25519)"*) ;; *) fail "That's not an ed25519 key: $fp";; esac
case "$fp" in *" deploy@ci "*) ;; *) fail "The comment should be deploy@ci: $fp";; esac
ssh-keygen -y -P '' -f keys/deploy_key >/dev/null 2>&1 || fail "The key has a passphrase; CI can't type one. Use -N ''"
[ -n "$(find keys/deploy_key -perm 600)" ] || fail "keys/deploy_key must be 600"
pass "ed25519 deploy key with comment deploy@ci, no passphrase, mode 600."
