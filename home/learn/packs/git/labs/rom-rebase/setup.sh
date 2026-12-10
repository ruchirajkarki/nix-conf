#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
isolate_git
init_bare origin.git
init_repo repo
commit_file repo base.txt $'base\n' "chore: init"
git -C repo remote add origin ../origin.git
git -C repo push -q -u origin main
# A teammate pushes to origin/main from a second clone.
git clone -q origin.git upstream
git -C upstream config user.name Teammate
git -C upstream config user.email team@example.com
git -C upstream config commit.gpgsign false
commit_file upstream teammate.txt $'upstream change\n' "feat: upstream commit"
git -C upstream push -q origin main
git -C repo remote set-head origin main
git -C repo switch -q -c feat/ui
commit_file repo ui.txt $'ui button\n' "feat: ui button"
