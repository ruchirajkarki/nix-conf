# Shared helpers for the git pack's labs. Every script starts with:
#   . "$LAB_LIB/_lib.sh"
# Setup must not depend on the learner's global git config (signing,
# hooks, templates), so setup.sh calls `isolate_git` first. verify.sh and
# solve.sh keep the learner's config so their aliases work.
set -euo pipefail

isolate_git() {
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
}

# init_repo DIR - new repo on main with a local identity and the pack's settings
init_repo() {
  mkdir -p "$1"
  git -C "$1" init -q -b main
  git -C "$1" config user.name "Sandbox Learner"
  git -C "$1" config user.email "learner@example.com"
  git -C "$1" config commit.gpgsign false
  git -C "$1" config rerere.enabled true
  git -C "$1" config merge.conflictStyle zdiff3
}

# commit_file DIR FILE CONTENT MESSAGE
commit_file() {
  mkdir -p "$(dirname "$1/$2")"
  printf '%s' "$3" > "$1/$2"
  git -C "$1" add "$2"
  git -C "$1" commit -q -m "$4"
}

# init_bare DIR - bare "origin" remote
init_bare() {
  mkdir -p "$1"
  git -C "$1" init -q --bare -b main
}

pass() { echo "$*"; exit 0; }
fail() { echo "$*"; exit 1; }
