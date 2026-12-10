#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir -p modules/site
cat > modules/site/main.tf <<'T'
variable "name" {
  type = string
}

variable "port" {
  type = number
}

resource "local_file" "conf" {
  filename = "${path.root}/sites/${var.name}.conf"
  content  = "port=${var.port}\n"
}

output "path" {
  value = local_file.conf.filename
}
T
cat > main.tf <<'T'
module "shop" {
  source = "./modules/site"
  name   = "shop"
  port   = 8080
}

module "blog" {
  source = "./modules/site"
  name   = "blog"
  port   = 8081
}

output "shop_path" {
  value = module.shop.path
}
T
tofu init -input=false >/dev/null && tofu apply -auto-approve -input=false >/dev/null
