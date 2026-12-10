#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
ssh-keygen -q -t ed25519 -C deploy@ci -N '' -f keys/deploy_key
