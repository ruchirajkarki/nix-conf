# DevOps track, stage 12: cloud fundamentals (AWS) with the floci emulator.
# Sources (as of 2026-12): AWS IAM policy evaluation logic
# https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_evaluation-logic.html ,
# AWS VPC docs https://docs.aws.amazon.com/vpc/latest/userguide/what-is-amazon-vpc.html ,
# AWS S3 docs https://docs.aws.amazon.com/s3/ , AWS SQS/SNS docs
# https://docs.aws.amazon.com/AWSSimpleQueueService/ , AWS Systems Manager Parameter Store &
# Secrets Manager docs, floci emulator https://github.com/floci-io/floci
{
  pkgs,
  tomlPack,
  ...
}:
tomlPack ./. {
  sharedLib = ../_shared/devops-lib.sh;
  labInputs = with pkgs; [awscli2 jq python3];
}
