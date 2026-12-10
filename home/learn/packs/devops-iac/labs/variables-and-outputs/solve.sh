#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > main.tf <<'T'
variable "env" {
  type    = string
  default = "staging"
}

resource "local_file" "config" {
  filename = "${path.module}/${var.env}.conf"
  content  = "env=${var.env}\n"
}

output "config_path" {
  value = local_file.config.filename
}
T
tofu init -input=false >/dev/null && tofu apply -auto-approve -input=false -var-file=prod.tfvars >/dev/null
