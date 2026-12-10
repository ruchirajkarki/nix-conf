#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
cat > work/Dockerfile <<'D'
FROM python:latest
RUN apt-get update
RUN apt-get install -y curl
ADD app.py /app/app.py
WORKDIR /app
CMD python app.py
D
printf 'ignored:\n  - DL3008\n' > work/.hadolint.yaml
cat > work/app.py <<'PY'
import http.server, os
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = b"hello from the container\n"
        self.send_response(200); self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)
http.server.HTTPServer(("0.0.0.0", int(os.environ.get("PORT", "8000"))), H).serve_forever()
PY
