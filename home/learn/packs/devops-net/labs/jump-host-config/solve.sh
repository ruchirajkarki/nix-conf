#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > ssh_config <<'C'
Host bastion
  HostName 203.0.113.10
  User ops

Host app
  HostName 10.0.1.5
  User deploy
  Port 2222
  ProxyJump bastion
C
