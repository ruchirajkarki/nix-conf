#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
echo "$LAB_PREFIX-api" > work/NAME
cat > work/run.sh <<R
#!/bin/sh
docker run -d --name $LAB_PREFIX-api alpine:3.21 sh -c 'if [ -z "\$DATABASE_URL" ]; then echo "fatal: DATABASE_URL is not set" >&2; exit 1; fi; echo "api started, db=\$DATABASE_URL"; exec sleep 3600'
R
(cd work && sh run.sh >/dev/null)
sleep 2
