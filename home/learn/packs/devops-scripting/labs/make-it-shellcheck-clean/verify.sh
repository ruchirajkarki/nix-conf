#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
out=$(shellcheck compress.sh 2>&1) || fail "shellcheck still complains:
$out"
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
cp compress.sh "$t/" && cd "$t" && echo hello > "my app.log" && echo x > plain.log
bash compress.sh "my app.log" plain.log >/dev/null 2>&1 || fail "compress.sh failed on a file name with a space"
[ -f "archive/my app.log.gz" ] && [ -f archive/plain.log.gz ] || fail "expected archive/my app.log.gz and archive/plain.log.gz"
[ "$(gzip -dc "archive/my app.log.gz")" = hello ] || fail "archive/my app.log.gz has the wrong content"
pass "ShellCheck-clean, and file names with spaces work."
