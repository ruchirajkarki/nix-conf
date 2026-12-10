#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
n=$(cat NAME)
state=$(docker inspect -f '{{.State.Status}}' "$n" 2>/dev/null) || fail "No container named $n. Run: sh run.sh"
[ "$state" = running ] || fail "$n is $state. What does docker logs $n say?"
docker logs "$n" 2>&1 | grep -q 'api started, db=postgres://db:5432/shop' || fail "$n is running but not with DATABASE_URL=postgres://db:5432/shop: $(docker logs "$n" 2>&1 | tail -1)"
grep -q 'DATABASE_URL=postgres://db:5432/shop' run.sh || fail "It's running, but fix run.sh too, so the next deploy works"
pass "The api is up with DATABASE_URL set, and run.sh is fixed."
