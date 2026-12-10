#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > "$LAB_WORKDIR/policy.json" <<'JSON'
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "TooWide",
      "Effect": "Allow",
      "Action": "*",
      "Resource": "*"
    }
  ]
}
JSON
