#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
aws ssm put-parameter --name "/$LAB_PREFIX/db-url" --type SecureString --value 'postgres://app@db/prod' --overwrite >/dev/null
aws secretsmanager create-secret --name "$LAB_PREFIX-api-key" --secret-string 'tok-prod-42' >/dev/null
