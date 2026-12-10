#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > compress.sh <<'S'
#!/usr/bin/env bash
set -euo pipefail
dest=archive
mkdir -p "$dest"
for f in "$@"; do
  gzip -c "$f" > "$dest/$(basename "$f").gz"
done
S
