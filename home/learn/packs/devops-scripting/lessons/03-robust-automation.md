# Robust automation: idempotency, cleanup, scheduling

## Idempotency: safe to run twice

Automation **will** be re-run: after a partial failure, by a teammate, by cron. Each step should
check before it changes anything:

| Not idempotent | Idempotent |
|---|---|
| `echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf` | `grep -qx 'net.ipv4.ip_forward=1' /etc/sysctl.conf \|\| echo ... >> ...` |
| `mkdir /srv/app` (fails the 2nd time) | `mkdir -p /srv/app` |
| `useradd deploy` | `id deploy >/dev/null 2>&1 \|\| useradd deploy` |
| `ln -s a b` | `ln -sfn a b` |

Tools like Ansible (stage 8) and OpenTofu (stage 7) build this in. When you write Bash, you have to
do it yourself.

## Always clean up: trap

```bash
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT      # runs on success, failure, or Ctrl-C
```

Use `mktemp` instead of fixed names like `/tmp/build`, so two runs never collide.

## Scheduling: cron

```
# m   h   dom mon dow   command
  30  2   *   *   *     /usr/local/bin/backup.sh >> /var/log/backup.log 2>&1
  */15 *  *   *   *     /usr/local/bin/healthcheck.sh
  0   9   *   *   1     /usr/local/bin/weekly-report.sh      # Mondays 09:00
```

Fields: minute, hour, day of month, month, day of week (0 or 7 = Sunday). Edit with `crontab -e`.
Cron runs with a tiny environment (a short PATH, no aliases), so use absolute paths and redirect
output to a log.

## Or: systemd timers

A `.timer` unit triggers a `.service` unit. You get logs in `journalctl`, retries, and
`Persistent=true` (run a missed job after the machine was off):

```ini
[Timer]
OnCalendar=*-*-* 02:30:00
Persistent=true
```

Your reminders on gorkha and the floci service on ktm are systemd units, declared in Nix.

## When to switch to Python

Bash is glue for running commands. Switch when you need data structures, JSON or HTTP logic, real
error handling, or tests. A good rule: past about 100 lines, or the moment you need a hash of arrays.

---

**Drill:** the Robustness and Scheduling categories.
**Labs:** `make-it-idempotent`, `schedule-it`.
