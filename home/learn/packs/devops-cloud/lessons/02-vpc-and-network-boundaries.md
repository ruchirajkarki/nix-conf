# VPC and network boundaries

A **VPC (Virtual Private Cloud)** is your isolated virtual network inside an AWS Region.

## Regions, AZs, and CIDR blocks

- A **Region** (e.g. `us-east-1`, `eu-central-1`) contains multiple **Availability Zones (AZs)** — physically separate data centers connected by low-latency fiber.
- Give the VPC a private RFC1918 block such as `10.20.0.0/16` (65,536 IPs).
- Carve it into smaller **subnets** (e.g. `/24`, 256 IPs each — AWS reserves 5 per subnet). Each subnet lives in **one AZ**.

## Public vs Private subnets

There is no "public" checkbox on a subnet. A subnet is public **if and only if** its route table sends `0.0.0.0/0` to an **Internet Gateway (IGW)** (and instances inside get public IPs):

- **Public subnets** (2+ AZs): Application Load Balancers, NAT Gateways, bastion hosts.
- **Private subnets** (2+ AZs): app containers/EC2 instances, databases, caches. Outbound internet (for pulling packages or calling external APIs) goes through a **NAT Gateway** in a public subnet, so nothing on the internet can initiate a connection inward.

## Security Groups vs NACLs

| | Security Group (SG) | Network ACL (NACL) |
|---|---|---|
| Scope | Attached to an instance / ENI / ALB | Attached to a subnet |
| State | **Stateful** (return traffic auto-allowed) | **Stateless** (must allow inbound + ephemeral outbound) |
| Rules | **Allow only** (implicit deny) | Numbered **Allow and Deny** |
| Best for | Day-to-day firewalling (`sg-app` -> `sg-db:5432`) | Emergency subnet-wide IP blocks |

Default to Security Groups and reference **source Security Group IDs** instead of IP addresses whenever services talk inside a VPC.
