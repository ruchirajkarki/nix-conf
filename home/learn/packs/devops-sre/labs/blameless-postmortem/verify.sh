#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f postmortem.md ] || fail "postmortem.md is missing"
python3 - <<'EOF'
import re, sys

text = open("postmortem.md").read()
low = text.lower()

for heading in ["## impact", "## timeline", "## root cause", "## action items"]:
    if heading not in low:
        print(f"Missing required section heading: {heading}")
        sys.exit(1)

for banned in ["human error", "careless", "by fault", "be more careful", "stupid", "negligent"]:
    if banned in low:
        print(f"Remove blame phrase {banned!r} — describe the missing systemic guardrail instead.")
        sys.exit(1)

m = re.search(r"##\s+Action Items(.*)", text, re.S | re.I)
actions = m.group(1) if m else ""
bullets = [line.strip() for line in actions.splitlines() if line.strip().startswith("-")]
valid = [b for b in bullets if re.search(r"@[A-Za-z0-9_-]+", b) and re.search(r"20\d\d-\d\d-\d\d", b)]
if len(valid) < 2:
    print(f"Need at least 2 action items under ## Action Items with an @owner and YYYY-MM-DD due date (found {len(valid)}).")
    sys.exit(1)

print("Blameless postmortem verified: systemic root cause and concrete owned action items!")
EOF
