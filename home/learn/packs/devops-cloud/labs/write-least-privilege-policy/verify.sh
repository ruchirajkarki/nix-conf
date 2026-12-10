#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f policy.json ] || fail "policy.json is missing"
python3 - <<'EOF'
import json, sys

try:
    doc = json.load(open("policy.json"))
except Exception as e:
    print(f"policy.json is not valid JSON: {e}")
    sys.exit(1)

if doc.get("Version") != "2012-10-17":
    print("Version must be '2012-10-17'")
    sys.exit(1)

stmts = doc.get("Statement")
if not isinstance(stmts, list) or not stmts:
    print("Statement must be a non-empty list")
    sys.exit(1)

def as_list(v):
    return v if isinstance(v, list) else ([v] if isinstance(v, str) else [])

has_list = False
has_get = False
has_deny_del = False

for st in stmts:
    eff = st.get("Effect")
    acts = as_list(st.get("Action"))
    res = as_list(st.get("Resource"))
    if "*" in acts or "s3:*" in acts:
        print("Remove wildcard Action ('*' or 's3:*') to enforce least privilege.")
        sys.exit(1)
    if "*" in res:
        print("Remove wildcard Resource '*' — scope to arn:aws:s3:::app-assets.")
        sys.exit(1)
    if eff == "Allow":
        if "s3:ListBucket" in acts and "arn:aws:s3:::app-assets" in res:
            has_list = True
        if "s3:GetObject" in acts and "arn:aws:s3:::app-assets/*" in res:
            has_get = True
    if eff == "Deny":
        if "s3:DeleteObject" in acts and "arn:aws:s3:::app-assets/*" in res:
            has_deny_del = True

if not has_list:
    print("Missing Allow for s3:ListBucket on bucket ARN arn:aws:s3:::app-assets")
    sys.exit(1)
if not has_get:
    print("Missing Allow for s3:GetObject on object ARN arn:aws:s3:::app-assets/*")
    sys.exit(1)
if not has_deny_del:
    print("Missing explicit Deny for s3:DeleteObject on arn:aws:s3:::app-assets/*")
    sys.exit(1)

print("Least-privilege S3 policy verified: scoped bucket/object ARNs and explicit DeleteObject deny!")
EOF
