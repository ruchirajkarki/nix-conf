#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > main.tf <<'T'
resource "local_file" "site" {
  for_each = var.sites
  filename = "${path.module}/sites/${each.key}.conf"
  content  = "port=${each.value}\n"
}
T
tofu init -input=false >/dev/null && tofu apply -auto-approve -input=false >/dev/null
