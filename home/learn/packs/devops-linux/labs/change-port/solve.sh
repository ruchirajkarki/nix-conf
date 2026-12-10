#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
sed -i.bak 's/^port=.*/port=8080/' app.conf
