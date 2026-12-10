#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
python3 - <<'PY'
s = open("app.yaml").read()
s = s.replace("selector: { app: web }", "selector: { app: shop-web }").replace("targetPort: 80\n", "targetPort: http\n")
open("app.yaml", "w").write(s)
PY
