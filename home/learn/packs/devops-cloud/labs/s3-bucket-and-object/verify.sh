#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
aws s3api head-bucket --bucket "$LAB_PREFIX" >/dev/null 2>&1 || fail "Bucket s3://$LAB_PREFIX does not exist yet (run: aws s3 mb s3://\$LAB_PREFIX)"
status=$(aws s3api get-bucket-versioning --bucket "$LAB_PREFIX" --query Status --output text 2>/dev/null || true)
[ "$status" = "Enabled" ] || fail "Bucket versioning is not Enabled (got: ${status:-none})"
body=$(aws s3 cp "s3://$LAB_PREFIX/hello.txt" - 2>/dev/null || true)
[ "$body" = "hello floci" ] || fail "Expected s3://$LAB_PREFIX/hello.txt to contain 'hello floci' (got: ${body:-missing})"
pass "Bucket s3://$LAB_PREFIX created, versioned, and hello.txt uploaded!"
