#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
cat > work/variables.tf <<'T'
variable "sites" {
  type = map(number)
  default = {
    shop = 8080
    blog = 8081
    api  = 8082
  }
}
T
