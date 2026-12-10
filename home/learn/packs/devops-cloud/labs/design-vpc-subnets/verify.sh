#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f subnets.json ] || fail "subnets.json is missing"
python3 - <<'EOF'
import ipaddress, json, sys

try:
    d = json.load(open("subnets.json"))
except Exception as e:
    print(f"Invalid JSON: {e}")
    sys.exit(1)

vpc = ipaddress.ip_network("10.20.0.0/16")
keys = ["public_a", "public_b", "private_a", "private_b"]
nets = []
for k in keys:
    val = d.get(k, "")
    try:
        n = ipaddress.ip_network(val, strict=True)
    except Exception:
        print(f"{k} ({val!r}) is not a valid CIDR (example: 10.20.1.0/24)")
        sys.exit(1)
    if n.prefixlen != 24:
        print(f"{k} must be a /24 subnet, got /{n.prefixlen}")
        sys.exit(1)
    if not n.subnet_of(vpc):
        print(f"{k} ({n}) is outside VPC {vpc}")
        sys.exit(1)
    for prev_k, prev_n in nets:
        if n.overlaps(prev_n):
            print(f"{k} ({n}) overlaps with {prev_k} ({prev_n})")
            sys.exit(1)
    nets.append((k, n))

if d.get("public_route_target") != "igw":
    print("public_route_target must be 'igw' (Internet Gateway)")
    sys.exit(1)
if d.get("private_route_target") != "nat":
    print("private_route_target must be 'nat' (NAT Gateway)")
    sys.exit(1)
if d.get("firewall_default") != "sg":
    print("firewall_default must be 'sg' (Security Groups are stateful instance firewalls)")
    sys.exit(1)

print("VPC subnet plan verified: 4 non-overlapping /24 subnets, IGW/NAT routing, SG default!")
EOF
