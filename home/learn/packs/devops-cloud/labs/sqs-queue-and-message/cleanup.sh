#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
url=$(aws sqs get-queue-url --queue-name "$LAB_PREFIX" --query QueueUrl --output text 2>/dev/null || true)
[ -n "$url" ] && aws sqs delete-queue --queue-url "$url" >/dev/null 2>&1 || true
