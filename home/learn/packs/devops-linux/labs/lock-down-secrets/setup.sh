#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
printf 'DB_PASSWORD=hunter2\n' > work/secret.env
printf '#!/bin/sh\necho deployed\n' > work/deploy.sh
chmod 644 work/secret.env work/deploy.sh
