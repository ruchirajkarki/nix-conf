#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f ssh_config ] || fail "Create ssh_config"
g() { ssh -G -F ssh_config "$1" 2>/dev/null | awk -v k="$2" '$1==k{print $2; exit}'; }
[ "$(g app hostname)" = 10.0.1.5 ] || fail "app: hostname is '$(g app hostname)', want 10.0.1.5"
[ "$(g app user)" = deploy ] || fail "app: user is '$(g app user)', want deploy"
[ "$(g app port)" = 2222 ] || fail "app: port is '$(g app port)', want 2222"
[ "$(g app proxyjump)" = bastion ] || fail "app: proxyjump is '$(g app proxyjump)', want bastion"
[ "$(g bastion hostname)" = 203.0.113.10 ] || fail "bastion: hostname is '$(g bastion hostname)', want 203.0.113.10"
[ "$(g bastion user)" = ops ] || fail "bastion: user is '$(g bastion user)', want ops"
pass "app jumps through bastion with the right user, host and port."
