#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
cat > work/main.tf <<'T'
resource "local_file" "config" {
  filename = "${path.module}/staging.conf"
  content  = "env=staging\n"
}
T
echo 'env = "prod"' > work/prod.tfvars
