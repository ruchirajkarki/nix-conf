#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir -p work/app
free_port > work/PORT
echo "COMPOSE_PROJECT_NAME=$LAB_PREFIX" > work/.env
cat > work/app/app.py <<'PY'
import http.server, os, socket
def incr():
    s = socket.create_connection((os.environ["REDIS_HOST"], 6379), timeout=3)
    s.sendall(b"*2\r\n$4\r\nINCR\r\n$6\r\nvisits\r\n")
    n = s.recv(64).decode().strip().lstrip(":")
    s.close()
    return n
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = f"visits={incr()}\n".encode()
        self.send_response(200); self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)
http.server.HTTPServer(("0.0.0.0", 8000), H).serve_forever()
PY
cat > work/app/Dockerfile <<'D'
FROM python:3.13-alpine
WORKDIR /app
COPY app.py .
USER nobody
CMD ["python", "app.py"]
D
