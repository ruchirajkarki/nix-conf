#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
isolate_git
init_repo repo
commit_file repo README.md $'# demo\n' "chore: init"
commit_file repo login.ts $'export const login = () => true\n' "feat: add login"
printf "test('login', () => {})\n" > repo/login.test.ts
git -C repo add login.test.ts
