# Control flow, functions and data

## Conditions

```bash
if [[ -f /etc/nginx/nginx.conf ]]; then echo "nginx configured"; fi
if grep -q "^port=" app.conf; then echo "has port"; fi       # any command works: 0 = true
if systemctl is-active --quiet nginx; then echo up; else echo down; fi
```

Common tests: `-f` file exists, `-d` directory, `-z "$s"` empty, `-n "$s"` non-empty, `==` and
`!=` for strings, and `-eq -lt -gt` for numbers.

## Loops

```bash
for host in gorkha ktm; do
  ssh "$host" uptime
done

while IFS= read -r line; do     # safe line-by-line reading
  echo "got: $line"
done < hosts.txt
```

## case for subcommands

```bash
case "${1:-}" in
  deploy)   deploy ;;
  rollback) rollback "${2:?version required}" ;;
  *)        echo "usage: $0 deploy|rollback VERSION" >&2; exit 1 ;;
esac
```

## Functions

```bash
retry() {           # retry N CMD... : run CMD up to N times
  local n=$1; shift
  local i
  for ((i = 1; i <= n; i++)); do
    "$@" && return 0
    sleep $((i * 2))
  done
  return 1
}
retry 3 curl -fsS https://example.com/health
```

`local` keeps variables inside the function. Functions return status codes, not values. To return
data, `echo` it and capture it with `$(...)`.

## Strings without extra tools

```bash
path=/var/log/nginx/access.log
echo "${path##*/}"     # access.log      (strip everything up to the last /)
echo "${path%.*}"      # /var/log/nginx/access   (strip the extension)
echo "${PORT:-8080}"   # default if unset
```

## JSON with jq

Most APIs and CLIs (kubectl, aws, gh) speak JSON. `jq` is how scripts read it:

```bash
jq '.servers | length' servers.json                      # count
jq -r '.servers[] | select(.healthy == false) | .name' servers.json   # names of unhealthy ones
aws s3api list-buckets | jq -r '.Buckets[].Name'
```

`-r` prints raw strings without the JSON quotes, ready for shell loops.

---

**Drill:** the Control flow, Variables and Data categories.
**Labs:** `backup-script`, `unhealthy-servers`.
