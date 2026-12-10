#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
tofu apply -auto-approve -input=false >/dev/null
sed -i.bak 's/workers=4/workers=8/' main.tf && rm -f main.tf.bak
tofu apply -auto-approve -input=false >/dev/null
