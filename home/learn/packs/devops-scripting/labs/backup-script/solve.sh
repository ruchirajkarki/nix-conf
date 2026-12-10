#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > backup.sh <<'S'
#!/usr/bin/env bash
set -euo pipefail
usage() { echo "usage: $0 SRC DEST" >&2; exit 1; }
[[ $# -eq 2 ]] || usage
src=$1; dest=$2
[[ -d $src ]] || { echo "no such directory: $src" >&2; exit 1; }
mkdir -p "$dest"
tar czf "$dest/$(basename "$src")-$(date +%F).tar.gz" -C "$(dirname "$src")" "$(basename "$src")"
S
