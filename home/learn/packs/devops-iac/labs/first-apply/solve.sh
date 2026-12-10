#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > main.tf <<'T'
resource "local_file" "motd" {
  filename = "${path.module}/motd.txt"
  content  = "managed by tofu\n"
}
T
tofu init -input=false >/dev/null && tofu apply -auto-approve -input=false >/dev/null
