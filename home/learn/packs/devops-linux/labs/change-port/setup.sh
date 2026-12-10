#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
printf 'name=shop\nport=3000\nreport_port=3000\nworkers=4\n' > work/app.conf
