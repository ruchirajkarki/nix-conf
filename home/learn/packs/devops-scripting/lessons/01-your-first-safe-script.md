# Your first safe script

Anything you type twice is worth a script. Anything a script does to a server should be **safe to
run again**. This lesson gives you a template you can start every script from.

## The template

```bash
#!/usr/bin/env bash
# backup.sh SRC DEST - archive SRC into DEST/<name>-<date>.tar.gz
set -euo pipefail

usage() { echo "usage: $0 SRC DEST" >&2; exit 1; }
log()   { echo "[$(date +%T)] $*" >&2; }

[[ $# -eq 2 ]] || usage
src=$1
dest=$2
[[ -d $src ]] || { log "no such directory: $src"; exit 1; }

mkdir -p "$dest"
archive="$dest/$(basename "$src")-$(date +%F).tar.gz"
tar czf "$archive" -C "$(dirname "$src")" "$(basename "$src")"
log "wrote $archive"
```

## Line by line

- `#!/usr/bin/env bash` means "run me with bash, wherever bash is installed". On your machines
  bash comes from Nix, not `/bin/bash`.
- `set -euo pipefail` is **strict mode**:
  - `-e`: stop on the first failing command, instead of carrying on in a broken state.
  - `-u`: using an unset variable is an error. That catches typos like `$DESTT`.
  - `-o pipefail`: `false | true` fails, instead of hiding the `false`.
- `usage` and `log` print to **stderr** (`>&2`), so stdout stays clean for real output.
- `[[ $# -eq 2 ]] || usage` validates arguments before doing anything.

## Quote every variable

```bash
file="my report.txt"
rm $file      # runs: rm my report.txt  -> tries to delete "my" and "report.txt"!
rm "$file"    # runs: rm "my report.txt"
```

Unquoted variables are split on spaces and expanded as globs. **Always write `"$var"`.** The same
goes for `"$@"` (all arguments, each kept whole) and `"${arr[@]}"`.

## Let ShellCheck review you

```sh
shellcheck backup.sh
```

ShellCheck finds unquoted variables (SC2086), useless `cat`, wrong tests and many more. Read the
wiki page for each code it prints. Run it in CI (stage 6) for every script in a repo.

## Exit codes are the contract

`exit 0` means success, anything else means failure. cron, systemd, CI and `&&` all act on this
number. A script that prints "ERROR" but exits 0 looks like success to everything that runs it.

---

**Drill:** the Basics and Structure categories.
**Lab:** `make-it-shellcheck-clean`.
