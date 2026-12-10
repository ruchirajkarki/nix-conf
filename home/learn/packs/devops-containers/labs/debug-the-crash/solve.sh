#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
sed -i.bak 's|docker run -d |docker run -d -e DATABASE_URL=postgres://db:5432/shop |' run.sh
docker rm -f "$(cat NAME)" >/dev/null
sh run.sh >/dev/null
sleep 2
