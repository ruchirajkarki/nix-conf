#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > subnets.json <<'JSON'
{
  "vpc_cidr": "10.20.0.0/16",
  "public_a": "10.20.1.0/24",
  "public_b": "10.20.2.0/24",
  "private_a": "10.20.11.0/24",
  "private_b": "10.20.12.0/24",
  "public_route_target": "igw",
  "private_route_target": "nat",
  "firewall_default": "sg"
}
JSON
