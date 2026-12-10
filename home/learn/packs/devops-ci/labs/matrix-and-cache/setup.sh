#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir -p work/.github/workflows
cat > work/.github/workflows/ci.yml <<'Y'
name: ci
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: actions/setup-node@v7
        with:
          node-version: 20
      - run: npm ci
      - run: npm test
Y
# actionlint finds workflows through the Git repository root.
git -C work init -q
