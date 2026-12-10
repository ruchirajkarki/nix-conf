#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
python3 - <<'PY'
import json, random
random.seed(11)
want = {"payments": 9, "orders": 6, "auth": 2}
lines = []
for svc, n in want.items():
    lines += [{"level": "error", "service": svc, "msg": "request failed"}] * n
for svc in ["payments", "orders", "auth", "search"]:
    lines += [{"level": random.choice(["info", "warn", "debug"]), "service": svc, "msg": "ok"} for _ in range(15)]
random.shuffle(lines)
with open("work/app.log", "w") as f:
    for i, l in enumerate(lines):
        l = dict(l, ts=f"2026-12-10T09:{i // 60:02d}:{i % 60:02d}Z")
        f.write(json.dumps(l) + "\n")
PY
