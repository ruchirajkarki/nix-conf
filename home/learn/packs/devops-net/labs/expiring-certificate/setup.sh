#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir -p work/certs
mk() { openssl req -x509 -newkey rsa:2048 -nodes -keyout /dev/null -out "work/certs/$1" -days "$2" -subj "/CN=$3" >/dev/null 2>&1; }
mk api.pem 398 api.shop.example
mk admin.pem 12 admin.shop.example
mk www.pem 90 www.shop.example
