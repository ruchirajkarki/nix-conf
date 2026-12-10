#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
# Started via bash, not a shebang: the Nix build sandbox has no /usr/bin/env.
printf 'while :; do sleep 1; done\n' > work/runaway-worker
nohup bash work/runaway-worker >/dev/null 2>&1 &
echo $! > work/runaway.pid
