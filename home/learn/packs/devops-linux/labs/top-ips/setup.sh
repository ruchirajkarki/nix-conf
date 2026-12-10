#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
python3 - <<'PY'
import random
random.seed(7)
counts = {"203.0.113.9": 41, "198.51.100.23": 29, "192.0.2.77": 17, "203.0.113.50": 9, "198.51.100.4": 5}
lines = []
for ip, n in counts.items():
    for _ in range(n):
        path = random.choice(["/", "/login", "/api/items", "/static/app.js"])
        code = random.choice([200, 200, 200, 304, 404, 500])
        lines.append(f'{ip} - - [10/Dec/2026:09:{random.randint(10,59)}:00 +0000] "GET {path} HTTP/1.1" {code} 512 "-" "curl/8.0"')
random.shuffle(lines)
open("work/access.log", "w").write("\n".join(lines) + "\n")
PY
