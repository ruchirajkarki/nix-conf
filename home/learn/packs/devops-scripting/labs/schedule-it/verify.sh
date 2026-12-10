#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
[ -f crontab ] || fail "Create crontab"
line() { grep -v '^[[:space:]]*#' crontab | awk -v c="$1" '$6==c{print $1,$2,$3,$4,$5; exit}'; }
b=$(line /usr/local/bin/backup.sh); h=$(line /usr/local/bin/healthcheck.sh); r=$(line /usr/local/bin/report.sh)
[ "$b" = "30 2 * * *" ] || fail "backup.sh schedule is '$b'; 02:30 daily is: 30 2 * * *"
case "$h" in "*/15 * * * *"|"0,15,30,45 * * * *") ;; *) fail "healthcheck.sh schedule is '$h'; every 15 minutes is: */15 * * * *";; esac
case "$r" in "0 9 * * 1"|"0 9 * * MON"|"0 9 * * mon"|"00 09 * * 1") ;; *) fail "report.sh schedule is '$r'; Mondays 09:00 is: 0 9 * * 1";; esac
pass "All three schedules are right."
