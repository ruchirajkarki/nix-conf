#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -d "$LAB_ROOT/hotfix" ] || fail "Expected a worktree directory at ../hotfix"
git worktree list | grep -q "\[hotfix\]" || fail "../hotfix exists but is not a worktree on branch hotfix: $(git worktree list)"
[ "$(git branch --show-current)" = main ] || fail "Your main checkout moved off main"
pass "Sibling worktree ../hotfix created on branch hotfix!"
