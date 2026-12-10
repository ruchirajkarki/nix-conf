# Shared helpers for the devops-* packs' labs, installed as labs/_lib.sh.
# Every lab script starts with:  . "$LAB_LIB/_lib.sh"
set -euo pipefail

pass() { echo "$*"; exit 0; }
fail() { echo "$*"; exit 1; }

# free_port: print a free TCP port on 127.0.0.1.
free_port() {
  python3 -c 'import socket; s = socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1])'
}

# wait_http URL [seconds]: wait until URL answers (any HTTP status).
wait_http() {
  local url=$1 tries=$(( ${2:-10} * 10 ))
  while ! curl -s -o /dev/null "$url"; do
    tries=$((tries - 1))
    [ "$tries" -gt 0 ] || return 1
    sleep 0.1
  done
}

# bg NAME CMD...: run CMD in the background; stop_bg kills everything started.
bg() {
  local name=$1; shift
  nohup "$@" >"$LAB_ROOT/.$name.log" 2>&1 &
  echo $! >"$LAB_ROOT/.$name.pid"
}
stop_bg() {
  local f
  for f in "$LAB_ROOT"/.*.pid; do
    [ -f "$f" ] || continue
    kill "$(cat "$f")" 2>/dev/null || true
    rm -f "$f"
  done
}

# answers FILE: FILE's non-empty lines, trimmed, whitespace collapsed.
answers() {
  [ -f "$1" ] || return 0
  sed -e 's/[[:space:]]\{1,\}/ /g' -e 's/^ //' -e 's/ $//' "$1" | grep -v '^$' || true
}

# answer_is FILE N EXPECTED...: line N of FILE equals one of EXPECTED.
answer_is() {
  local file=$1 n=$2 got want; shift 2
  got=$(answers "$file" | sed -n "${n}p")
  for want in "$@"; do [ "$got" = "$want" ] && return 0; done
  return 1
}
