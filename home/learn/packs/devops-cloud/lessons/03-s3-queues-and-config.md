# S3, queues, and configuration

Three managed building blocks appear in almost every cloud architecture:

## 1. S3 (object storage)

S3 stores arbitrary blobs ("objects") addressed by `(bucket, key)`. There are no real directories — `/` in a key is just a prefix convention.

- Turn on **Block Public Access** by default. Serve public web assets through a CDN (CloudFront with Origin Access Control) rather than making a bucket public.
- Turn on **Versioning** on buckets that hold OpenTofu state or backups so accidental overwrites can be rolled back.

## 2. SQS and SNS (decoupling)

Synchronous HTTP calls chain failures together. Queues absorb spikes and isolate slow work:

- **SQS (Simple Queue Service)**: point-to-point queue. A worker receives a message, which becomes invisible to other workers for the **visibility timeout**. Once finished, the worker deletes it using its `ReceiptHandle`. If processing fails repeatedly (`maxReceiveCount`), SQS moves the poison message to a **Dead-Letter Queue (DLQ)** for inspection.
- **SNS (Simple Notification Service)**: pub/sub fan-out. Publish one event to an SNS topic and deliver copies to multiple SQS queues, email, or HTTP endpoints.

## 3. SSM Parameter Store vs Secrets Manager

- **SSM Parameter Store**: hierarchical paths (`/prod/api/port`, `/prod/api/token`), `String` or KMS-encrypted `SecureString`, free for standard parameters. Great for config and static secrets.
- **Secrets Manager**: paid per secret, built for **automatic credential rotation** (e.g. rotating RDS passwords on a schedule) and cross-account secret sharing.
