# The workflow, and state

## A whole configuration

```hcl
# main.tf
terraform {
  required_providers {
    local = { source = "hashicorp/local" }
  }
}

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
```

The `local` provider manages files on disk. It's perfect for learning the workflow without a cloud
account. Stage 12 runs the same workflow against AWS (on floci).

## The loop

```sh
tofu init          # download providers/modules (once, and after adding new ones)
tofu fmt           # canonical formatting
tofu validate      # is the config valid?
tofu plan          # preview: + create, ~ change, - destroy, -/+ replace
tofu apply         # do it (asks for "yes")
tofu output        # read outputs; tofu output -raw config_path for scripts
tofu destroy       # remove everything this config manages
```

Read every plan. **`-/+` (replace)** on a database means delete it and create a new one, losing its
data. In teams, the plan goes into the pull request for review, and CI applies after merge.

## Variables

Set them with `-var env=prod`, a file (`-var-file=prod.tfvars`, which contains `env = "prod"`),
or the environment (`TF_VAR_env=prod`). `terraform.tfvars` is loaded automatically.

## State: OpenTofu's memory

After apply, OpenTofu writes **`terraform.tfstate`**: for each resource address (`local_file.config`),
the real object's ID and attributes. That's how it knows the file or bucket "belongs" to it.

- `tofu state list` shows what's managed. `tofu state show <addr>` shows one resource.
- **State holds secrets in plain text** (generated passwords, keys). Never commit it. Add
  `*.tfstate*` and `.terraform/` to `.gitignore`.
- Teams keep state in a **remote backend** (S3, GCS, Postgres) with **locking**, so two applies
  can't run at once.
- Commit **`.terraform.lock.hcl`**. It pins provider versions and checksums.

## Drift

Someone edits a managed file or clicks in the console. Reality no longer matches the code. That's
**drift**. `tofu plan` shows it as a change. `tofu apply` puts things back. If the manual change was
right, update the code instead. `tofu plan -refresh-only` shows drift without proposing fixes.

---

**Drill:** the Workflow and State categories.
**Labs:** `first-apply`, `variables-and-outputs`, `fix-the-drift`.
