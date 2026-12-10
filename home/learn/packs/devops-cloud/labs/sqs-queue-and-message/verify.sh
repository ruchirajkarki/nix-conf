#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
url=$(aws sqs get-queue-url --queue-name "$LAB_PREFIX" --query QueueUrl --output text 2>/dev/null || true)
[ -n "$url" ] || fail "Queue $LAB_PREFIX does not exist yet (run: aws sqs create-queue --queue-name \$LAB_PREFIX)"
msg=$(aws sqs receive-message --queue-url "$url" --max-number-of-messages 1 --visibility-timeout 0 --query 'Messages[0].Body' --output text 2>/dev/null || true)
[ "$msg" = '{"job":"deploy"}' ] || fail "Expected message '{"job":"deploy"}' in queue $LAB_PREFIX (got: ${msg:-empty})"
pass "SQS queue $LAB_PREFIX created and received job message!"
