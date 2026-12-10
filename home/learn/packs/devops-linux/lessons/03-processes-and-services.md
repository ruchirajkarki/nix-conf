# Processes, signals and services

A **process** is a running program, with a PID (process ID), an owner and a parent.

```sh
ps aux                      # every process: USER PID %CPU %MEM ... COMMAND
ps aux | grep '[n]ginx'     # the [n] trick stops grep matching itself
top                         # live view (htop is friendlier); press q to quit
uptime                      # load average over 1, 5, 15 minutes
```

**Load average** counts tasks running or waiting for CPU (or disk). Compare it to the number of CPU
cores (`nproc`). A load of 4.0 is busy-but-fine on 4 cores, and badly overloaded on 1.

## Signals: how you talk to processes

| Signal | Number | Meaning | Sent by |
|---|---|---|---|
| SIGTERM | 15 | "please shut down cleanly" | `kill <pid>` (the default) |
| SIGINT | 2 | interrupt | Ctrl-C |
| SIGHUP | 1 | "reload your config" (by convention) | `kill -HUP <pid>`, `nginx -s reload` |
| SIGKILL | 9 | stop **now**; can't be caught or cleaned up | `kill -9 <pid>` |

Always try TERM first and give it a few seconds. KILL skips cleanup, so temp files, locks and
half-written data are left behind.

## Background jobs in your shell

```sh
long-task &        # start in the background
jobs               # list jobs
fg %1              # bring job 1 back; Ctrl-Z suspends it again, `bg` resumes it in the background
nohup long-task &  # keep running after you log out
```

## Services: systemd

Long-running programs (nginx, docker, sshd) are **services** managed by **systemd**, the first
process (PID 1) on most modern Linux systems.

```sh
systemctl status nginx              # running? since when? last log lines
sudo systemctl restart nginx        # stop + start
sudo systemctl reload nginx         # re-read config without dropping connections (if supported)
sudo systemctl enable --now nginx   # start now AND at every boot
journalctl -u nginx --since '10 min ago'   # this service's logs
journalctl -u nginx -f              # follow live
```

If a service won't start, `systemctl status` shows the last error, and `journalctl -u` shows the
whole story. Your floci emulator on ktm is a systemd **user** service (`systemctl --user status floci`).

## Resources

```sh
df -h        # disk space per filesystem
du -sh * | sort -h   # which folder is big
free -h      # memory; read the "available" column, not "free"
```

---

**Drill:** the Processes, Services and Resources categories.
**Lab:** `stop-runaway`.
