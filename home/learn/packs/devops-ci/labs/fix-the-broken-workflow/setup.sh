#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir -p work/.github/workflows
cat > work/.github/workflows/deploy.yml <<'Y'
name: deploy
on:
  push:
    branches: [main]
jobs:
  build:
    runs-on: ubuntu-lastest
    steps:
      - uses: actions/checkout@v7
      - run: make build
  deploy:
    needs: biuld
    runs-on: ubuntu-latest
    steps:
      - run: echo "deploying ${{ github.sha }"
Y
# actionlint finds workflows through the Git repository root.
git -C work init -q
