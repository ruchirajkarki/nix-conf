#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f backup.sh ] || fail "Create backup.sh"
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
if bash backup.sh >"$t/out" 2>"$t/err"; then fail "With no arguments backup.sh should exit non-zero"; fi
[ -s "$t/err" ] || fail "With no arguments, print a usage line to stderr (echo ... >&2)"
if bash backup.sh "$t/nope" "$t/b" >/dev/null 2>&1; then fail "A missing SRC directory should make backup.sh exit non-zero"; fi
bash backup.sh site "$t/backups/daily" >/dev/null 2>&1 || fail "bash backup.sh site DEST failed"
a="$t/backups/daily/site-$(date +%F).tar.gz"
[ -f "$a" ] || fail "Expected $(basename "$a") in DEST; found: $(ls "$t/backups/daily" 2>/dev/null | tr '\n' ' ')"
tar tzf "$a" | grep -q 'site/css/app.css' || fail "The archive should contain site/css/app.css (archive the directory itself)"
pass "backup.sh validates its input and writes site-$(date +%F).tar.gz."
