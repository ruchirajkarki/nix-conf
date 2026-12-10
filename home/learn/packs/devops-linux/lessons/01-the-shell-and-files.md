# The shell and the filesystem

Almost every server you will manage runs Linux and has no screen. You talk to it through a **shell**
(bash or zsh) over SSH. The shell runs programs and connects their inputs and outputs. Getting fast
here pays off in every later stage.

## Where things live

Linux follows the Filesystem Hierarchy Standard. You don't need all of it, just these:

| Path | Holds | Example |
|---|---|---|
| `/etc` | system-wide configuration | `/etc/nginx/nginx.conf`, `/etc/ssh/sshd_config` |
| `/var/log` | logs | `/var/log/syslog`, `/var/log/nginx/access.log` |
| `/var/lib` | app state and data | `/var/lib/docker`, `/var/lib/postgresql` |
| `/usr/bin`, `/usr/local/bin` | programs | `/usr/local/bin/docker` on ktm |
| `/home/<user>` | user homes | `/home/subash` |
| `/tmp` | scratch space, often cleared on reboot | |
| `/proc` | live kernel and process info, generated on read | `/proc/loadavg`, `/proc/<pid>/` |

"Everything is a file": devices, processes and kernel settings all appear as paths, so the same
tools (`cat`, `grep`, `ls`) work on all of them.

## Moving around and looking

```sh
pwd                 # where am I?
cd /var/log         # go there; `cd -` goes back, `cd` alone goes home
ls -lah             # long list, all files (dotfiles too), human sizes
less syslog         # page through a file: /word searches, n next, G end, q quit
tail -n 50 -f app.log   # last 50 lines, then keep following
```

## Creating, copying, deleting

```sh
mkdir -p /srv/app/releases     # -p: create parents, no error if it exists (safe to re-run)
cp -a site/ /srv/site/         # -a: recursive and keeps permissions/timestamps
mv old.conf old.conf.bak
ln -sfn releases/v42 current   # symlink; "current" now points at v42
rm -rf ./build                 # recursive, no prompt
```

`rm -rf "$DIR/"` with an empty `$DIR` becomes `rm -rf /`. In scripts, write `rm -rf "${DIR:?}/"` so
the shell stops if `DIR` is empty.

## Finding things

```sh
find /var/log -name '*.log' -mtime +7      # .log files older than 7 days
find . -type f -size +100M                 # files over 100 MB
grep -rn 'listen' /etc/nginx               # which file:line mentions "listen"
```

`find` can also act on what it finds: `-delete`, or `-exec gzip {} +`.

## Getting help

`man find` is the full manual (`/` to search inside). `find --help` gives a short summary, and
`tldr find` (if installed) gives examples. Read `man` before guessing a flag on a production box.

---

**Drill:** the Files category, with `learn devops-linux drill`.
**Lab:** `old-logs` (find and delete old files safely).
