#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
aws ssm delete-parameter --name "/$LAB_PREFIX/db-url" >/dev/null 2>&1 || true
aws secretsmanager delete-secret --secret-id "$LAB_PREFIX-api-key" --force-delete-without-recovery >/dev/null 2>&1 || true
