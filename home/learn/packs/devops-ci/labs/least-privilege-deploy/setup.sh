#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir -p work/.github/workflows
cat > work/.github/workflows/deploy.yml <<'Y'
name: deploy
on:
  push:
    branches: [main]
permissions: write-all
jobs:
  deploy:
    runs-on: ubuntu-latest
    environment: production
    steps:
      - uses: actions/checkout@v7
      - uses: aws-actions/configure-aws-credentials@v6
        with:
          aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
          aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
          aws-region: us-east-1
      - run: aws s3 sync dist/ s3://shop-site/
Y
# actionlint finds workflows through the Git repository root.
git -C work init -q
