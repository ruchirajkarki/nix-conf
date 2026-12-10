#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
port=$(free_port); echo "$port" > work/PORT
printf '/health\n/orders\n/users\n/search\n/payments\n/reports\n' > work/endpoints.txt
cat > work/.server.py <<'PY'
import http.server, sys
CODES = {"/health": 200, "/orders": 200, "/users": 200, "/search": 404, "/payments": 503, "/reports": 301}
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        code = CODES.get(self.path, 404)
        self.send_response(code)
        if code == 301: self.send_header("Location", "/reports/")
        self.end_headers()
        self.wfile.write(b"ok\n" if code == 200 else b"error\n")
    def log_message(self, *a): pass
http.server.HTTPServer(("127.0.0.1", int(sys.argv[1])), H).serve_forever()
PY
bg api python3 work/.server.py "$port"
wait_http "http://127.0.0.1:$port/health" 10 || fail "test API did not start"
