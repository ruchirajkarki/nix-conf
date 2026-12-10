#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work && cd work
# Assembled at runtime so the full fake token never appears in this repo.
tok="$(printf '%s%s' ghp R7kQ2mZx9LpW4vNc8TbY3sHd6FjA1eUoXi5G | sed 's/^ghp/ghp_/')"
git init -q && git config user.email learner@example.com && git config user.name Learner && git config commit.gpgsign false
printf 'export const config = {\n  apiUrl: "https://api.example.com",\n  githubToken: "%s",\n};\n' "$tok" > config.js
printf 'GITHUB_TOKEN=%s\n' "$tok" > .env
git add -A && git commit -qm "initial"
