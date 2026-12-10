#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
cat > work/provision.sh <<'S'
#!/usr/bin/env bash
set -euo pipefail
dir=${1:?usage: provision.sh DIR}
mkdir "$dir/releases"
mkdir "$dir/releases/v2"
touch "$dir/app.conf"
echo 'max_connections=200' >> "$dir/app.conf"
ln -s releases/v2 "$dir/current"
S
