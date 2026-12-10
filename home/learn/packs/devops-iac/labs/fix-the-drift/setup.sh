#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
cat > work/main.tf <<'T'
resource "local_file" "app" {
  filename = "${path.module}/app.conf"
  content  = "workers=4\n"
}
T
(cd work && TF_IN_AUTOMATION=1 tofu init -input=false >/dev/null && tofu apply -auto-approve -input=false >/dev/null)
printf 'workers=64\n# changed by hand during an incident\n' > work/app.conf
