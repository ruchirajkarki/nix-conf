#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
cat > work/questions.txt <<'Q'
1. How many IP addresses are in 10.20.0.0/26? (a number)
2. What is the last address in 192.168.4.0/23? (an IP)
3. Is 172.31.200.5 a private RFC 1918 address? (yes or no)
4. Split 10.0.0.0/24 into 4 equal subnets. Which is the third? (CIDR, e.g. 10.0.0.0/26)
5. What is the longest prefix (smallest network) with room for 500 host addresses? (e.g. /22)
Q
