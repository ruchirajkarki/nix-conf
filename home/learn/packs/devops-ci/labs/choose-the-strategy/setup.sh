#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
cat > work/scenarios.txt <<'S'
1. Payments service, millions of requests a day. You want 2% of real traffic on the new version first, watching error rates before going further.
2. A new checkout page is merged to main but must stay hidden until marketing launches it next week, then be shown to 10% of users.
3. A release must be switchable back to the previous version within seconds, and you can afford to run two full copies for an hour.
4. An internal batch tool with one instance; a few minutes of downtime at night is fine and simplicity matters most.
5. A Kubernetes Deployment with 6 replicas; you want zero downtime without paying for extra capacity, replacing pods a couple at a time.
S
