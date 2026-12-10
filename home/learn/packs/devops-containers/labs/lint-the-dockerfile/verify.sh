#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
out=$(hadolint Dockerfile 2>&1) || fail "hadolint still reports:
$out"
u=$(awk 'toupper($1)=="USER"{u=$2} END{print u}' Dockerfile)
case "$u" in ""|root|0) fail "Add a non-root USER (the last USER is '${u:-none}')";; esac
grep -qi '^FROM python:latest' Dockerfile && fail "Pin the base image instead of :latest"
pass "hadolint is clean and the image runs as $u."
