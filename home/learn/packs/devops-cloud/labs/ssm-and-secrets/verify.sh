#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
ptype=$(aws ssm get-parameter --name "/$LAB_PREFIX/db-url" --with-decryption --query 'Parameter.Type' --output text 2>/dev/null || true)
pval=$(aws ssm get-parameter --name "/$LAB_PREFIX/db-url" --with-decryption --query 'Parameter.Value' --output text 2>/dev/null || true)
[ "$ptype" = "SecureString" ] || fail "SSM parameter /$LAB_PREFIX/db-url must exist with type SecureString (got: ${ptype:-missing})"
[ "$pval" = "postgres://app@db/prod" ] || fail "SSM parameter /$LAB_PREFIX/db-url has wrong value (got: ${pval:-empty})"
sval=$(aws secretsmanager get-secret-value --secret-id "$LAB_PREFIX-api-key" --query SecretString --output text 2>/dev/null || true)
[ "$sval" = "tok-prod-42" ] || fail "Secrets Manager secret $LAB_PREFIX-api-key must have value 'tok-prod-42' (got: ${sval:-missing})"
pass "Both SSM SecureString parameter and Secrets Manager secret verified!"
