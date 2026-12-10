#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
gitleaks dir config.js --no-banner >/dev/null 2>&1 || fail "gitleaks still finds a secret in config.js"
grep -q 'process.env.GITHUB_TOKEN' config.js || fail "config.js should read process.env.GITHUB_TOKEN"
git ls-files --error-unmatch .env >/dev/null 2>&1 && fail ".env is still tracked: git rm --cached .env"
[ -f .env ] || fail "Keep .env on disk (only stop tracking it)"
git check-ignore -q .env || fail "Add .env to .gitignore"
[ -z "$(git status --porcelain)" ] || fail "Commit your changes (git status isn't clean)"
pass "No secret in the code, .env untracked and ignored, committed. (Now: rotate the token.)"
