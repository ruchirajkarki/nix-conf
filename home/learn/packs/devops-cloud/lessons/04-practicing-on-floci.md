# Practicing safely on floci

Real AWS accounts cost money and carry real blast radius. Your Nix config runs **[floci](https://github.com/floci-io/floci)** — an MIT-licensed local AWS emulator — as a systemd user service on **ktm**, reachable over Tailscale from every machine via `$FLOCI_ENDPOINT`.

## How `learn devops-cloud lab` uses it

When you launch a lab with `"requires": ["floci"]`, `learn` checks `$FLOCI_ENDPOINT/_floci/health` and automatically exports:

```sh
AWS_ENDPOINT_URL=$FLOCI_ENDPOINT
AWS_ACCESS_KEY_ID=test
AWS_SECRET_ACCESS_KEY=test
AWS_DEFAULT_REGION=us-east-1
```

That means you type ordinary `aws s3 ...`, `aws sqs ...`, `aws ssm ...`, and `aws secretsmanager ...` commands, and they can **never** hit a real AWS account. Each lab prefixes its buckets, queues, and secrets with `$LAB_PREFIX` and cleans them up when you exit.

## What is enabled (and why)

`home/floci.nix` runs floci **without mounting the Docker socket**, because mounting `/var/run/docker.sock` would let anyone on the tailnet launch containers on ktm. As a result:

- **Works in-process**: S3, IAM, STS, SQS, SNS, DynamoDB, SSM Parameter Store, Secrets Manager, KMS, CloudWatch, EventBridge, Route53, CloudFormation.
- **Intentionally off**: Docker-backed services (Lambda execution, EC2, ECS, EKS, RDS). State lives in memory and resets cleanly if the floci service restarts.
