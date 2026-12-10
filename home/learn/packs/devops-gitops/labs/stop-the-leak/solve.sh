#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
sed -i.bak 's/githubToken: ".*"/githubToken: process.env.GITHUB_TOKEN/' config.js && rm -f config.js.bak
git rm -q --cached .env && echo .env >> .gitignore
git add -A && git commit -qm "stop tracking secrets"
