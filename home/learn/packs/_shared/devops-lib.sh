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

# echo_backend NAME PORT: start a tiny HTTP app on 127.0.0.1:PORT that answers
# every request with JSON: its NAME, the path, and the Host, X-Forwarded-For,
# X-Real-IP and X-Forwarded-Proto headers it received.
echo_backend() {
  local name=$1 port=$2
  cat > "$LAB_ROOT/.echo_backend.py" <<'PY'
import http.server, json, sys
NAME, PORT = sys.argv[1], int(sys.argv[2])
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = json.dumps({"backend": NAME, "path": self.path,
            "host": self.headers.get("Host"), "xff": self.headers.get("X-Forwarded-For"),
            "real_ip": self.headers.get("X-Real-IP"), "proto": self.headers.get("X-Forwarded-Proto")}).encode()
        self.send_response(200); self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)
    def log_message(self, *a): pass
http.server.ThreadingHTTPServer(("127.0.0.1", PORT), H).serve_forever()
PY
  bg "backend-$name" python3 "$LAB_ROOT/.echo_backend.py" "$name" "$port"
  wait_http "http://127.0.0.1:$port/" 10
}

# nginx_up DIR: start nginx with DIR as prefix and DIR/nginx.conf, as this
# user, logging to stderr. nginx_down DIR stops it.
nginx_up() {
  local d=$1
  nginx -e stderr -p "$d" -c "$d/nginx.conf" -g "pid $d/nginx.pid;" >"$d/.nginx.out" 2>&1
}
nginx_down() {
  local d=$1
  [ -f "$d/nginx.pid" ] && kill "$(cat "$d/nginx.pid")" 2>/dev/null || true
  rm -f "$d/nginx.pid"
}
