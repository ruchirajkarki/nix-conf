# Many resources: for_each and modules

## for_each: one resource per item

```hcl
variable "sites" {
  type = map(number)
  default = {
    shop = 8080
    blog = 8081
    api  = 8082
  }
}

resource "local_file" "site" {
  for_each = var.sites
  filename = "${path.module}/sites/${each.key}.conf"
  content  = "port=${each.value}\n"
}
```

Addresses become `local_file.site["shop"]`, `local_file.site["blog"]`, and so on.

**for_each or count?** `count = 3` addresses instances by position: `[0]`, `[1]`, `[2]`. Remove the
middle one and everything after it shifts, so OpenTofu destroys and recreates the wrong resources.
`for_each` addresses by **name**, so removing `blog` touches only `blog`. Use `count` for "N identical
things" and `for_each` for "things with names".

## Modules: reusable building blocks

A module is a folder of `.tf` files with variables (inputs) and outputs. The root config calls it:

```
.
├── main.tf
└── modules/
    └── site/
        ├── main.tf        # resources using var.name, var.port
        ├── variables.tf   # variable "name" {}  variable "port" {}
        └── outputs.tf     # output "path" { value = ... }
```

```hcl
module "shop" {
  source = "./modules/site"
  name   = "shop"
  port   = 8080
}

output "shop_config" {
  value = module.shop.path
}
```

After adding a module, run `tofu init` again. In real projects a module bundles everything one
"thing" needs: a site's bucket, CDN, DNS record and certificate. The registry
(registry.opentofu.org) has thousands of shared modules. Read them before you trust them.

## Protecting what matters

```hcl
resource "aws_db_instance" "main" {
  # ...
  lifecycle {
    prevent_destroy = true    # plan errors instead of destroying it
  }
}
```

`create_before_destroy` (build the replacement before deleting the old one, for zero downtime) and
`ignore_changes` (fields another system manages) are the other everyday lifecycle settings.

---

**Drill:** the Language and Modules categories.
**Labs:** `many-sites-with-for-each`, `make-a-module`.
