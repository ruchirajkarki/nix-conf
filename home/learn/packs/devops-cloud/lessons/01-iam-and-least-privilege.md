# IAM and least privilege

Every API call in AWS — whether from the console, `aws` CLI, OpenTofu, or an application SDK — goes through IAM.

## Users vs Roles

- **IAM User**: permanent identity with long-lived access keys (`AKIA...`). Avoid for workloads and CI — leaked static keys stay valid until revoked.
- **IAM Role**: no permanent password or key. A trusted principal (an EC2 instance, an EKS pod via IRSA, or GitHub Actions via OIDC) calls **STS `AssumeRole`** and receives short-lived credentials (`ASIA...` + session token) that expire automatically.

Always check who you are before running mutating commands:

```sh
aws sts get-caller-identity
```

## Policy evaluation logic

AWS evaluates all applicable policies with one simple rule:

1. **Default**: everything is **implicitly denied**.
2. **Explicit Allow**: at least one policy must allow the `Action` on the `Resource`.
3. **Explicit Deny**: **always wins** over every Allow — even `AdministratorAccess`.

## Anatomy of a policy

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ReadAssets",
      "Effect": "Allow",
      "Action": ["s3:GetObject"],
      "Resource": "arn:aws:s3:::app-assets/*"
    },
    {
      "Sid": "ListAssetsBucket",
      "Effect": "Allow",
      "Action": ["s3:ListBucket"],
      "Resource": "arn:aws:s3:::app-assets"
    }
  ]
}
```

Notice the classic S3 gotcha: `s3:ListBucket` applies to the **bucket ARN** (`arn:aws:s3:::app-assets`), while `s3:GetObject` / `s3:PutObject` apply to the **object ARN** (`arn:aws:s3:::app-assets/*`). Putting only one of them is the most common reason for `403 AccessDenied`.
