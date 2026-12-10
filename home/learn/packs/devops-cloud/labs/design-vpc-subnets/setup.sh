#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > "$LAB_WORKDIR/subnets.json" <<'JSON'
{
  "vpc_cidr": "10.20.0.0/16",
  "public_a": "",
  "public_b": "",
  "private_a": "",
  "private_b": "",
  "public_route_target": "",
  "private_route_target": "",
  "firewall_default": ""
}
JSON
