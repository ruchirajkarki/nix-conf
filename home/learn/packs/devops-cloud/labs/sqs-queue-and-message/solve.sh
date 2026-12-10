#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
url=$(aws sqs create-queue --queue-name "$LAB_PREFIX" --query QueueUrl --output text)
aws sqs send-message --queue-url "$url" --message-body '{"job":"deploy"}' >/dev/null
