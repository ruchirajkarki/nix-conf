#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > crontab <<'C'
30 2 * * * /usr/local/bin/backup.sh
*/15 * * * * /usr/local/bin/healthcheck.sh
0 9 * * 1 /usr/local/bin/report.sh
C
