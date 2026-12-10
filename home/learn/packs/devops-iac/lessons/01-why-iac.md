# Why infrastructure as code

Picture building a server by clicking through a cloud console: a VM, a firewall rule, a DNS
record, a bucket. Six months later:

- Nobody remembers every setting.
- Staging and production quietly differ.
- Rebuilding after a disaster means clicking it all again, from memory, under pressure.

**Infrastructure as Code (IaC)** puts that infrastructure in text files in Git. A tool reads them
and makes reality match. You get code review, history, and the ability to rebuild from scratch.

## Declarative: describe the end state

```hcl
resource "aws_s3_bucket" "site" {
  bucket = "shop-site"
}
```

You don't write "create a bucket". You write "a bucket named shop-site exists". The tool compares
that with reality and works out the steps: create it, change it, or do nothing. Running it twice
changes nothing the second time. It is **idempotent** (stage 3) by design.

## Terraform and OpenTofu

**Terraform** (HashiCorp, 2014) made this approach standard, with providers for almost every API:
AWS, Cloudflare, GitHub, Kubernetes, and more. On 2023-08-10 HashiCorp moved Terraform to the
Business Source License. The community forked the last open version as **OpenTofu** under the Linux
Foundation (GA January 2024, MPL-licensed).

For learning, they're the same: the same HCL language, the same `init / plan / apply`, the same
providers. This track uses `tofu`, because nixpkgs ships OpenTofu while Terraform is unfree.
Everything here applies to `terraform` too.

## You already do IaC

Your `~/nix-conf` declares the software, dotfiles and services of four machines. `make check` is
like `plan` (validate without changing anything), and `nd` is `apply`. The floci service on ktm
exists because a `.nix` file says it should. OpenTofu does the same for cloud **APIs**: buckets,
DNS, IAM, VMs. Many teams use both.

## IaC everywhere

| Tool | Manages | Stage |
|---|---|---|
| OpenTofu / Terraform | cloud resources through APIs | 7 (this one), 12 |
| Ansible | software and config *inside* servers | 8 |
| Kubernetes manifests + GitOps | workloads in a cluster | 9, 11 |
| Nix | packages and config of whole machines | you live in it |

---

**Drill:** the Concepts category.
**Next:** the workflow and state.
