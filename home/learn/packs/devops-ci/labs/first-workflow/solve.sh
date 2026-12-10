#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > .github/workflows/ci.yml <<'Y'
name: ci
on:
  push:
    branches: [main]
  pull_request:
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - run: make test
Y
