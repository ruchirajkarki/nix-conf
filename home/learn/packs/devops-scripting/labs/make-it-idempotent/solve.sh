#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > provision.sh <<'S'
#!/usr/bin/env bash
set -euo pipefail
dir=${1:?usage: provision.sh DIR}
mkdir -p "$dir/releases/v2"
touch "$dir/app.conf"
grep -qx 'max_connections=200' "$dir/app.conf" || echo 'max_connections=200' >> "$dir/app.conf"
ln -sfn releases/v2 "$dir/current"
S
