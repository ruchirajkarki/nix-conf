#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
aws s3 mb "s3://$LAB_PREFIX"
aws s3api put-bucket-versioning --bucket "$LAB_PREFIX" --versioning-configuration Status=Enabled
aws s3 cp hello.txt "s3://$LAB_PREFIX/hello.txt"
