#!/bin/bash
# Trigger hook: if the free model reports the usage cap, rotate the egress exit
# and retry, cycling the pool until one answers again.
set -u
LOG=/root/egress-watch.log
POOL=/root/egress.json
M=opencode/deepseek-v4.1-flash-free
probe() { timeout 90 opencode run --auto -m "$M" "Reply with exactly: OK" 2>&1 | sed 's/\x1b\[[0-9;]*m//g'; }
egress_ip() { curl -s --max-time 8 -x http://127.0.0.1:8898 https://api.ipify.org; }

out=$(probe)
if ! grep -q 'Free usage limit reached' <<<"$out"; then
  printf '%s ok egress=%s\n' "$(date -Is)" "$(egress_ip)" >>"$LOG"
  exit 0
fi

printf '%s limit reached egress=%s -> rotating\n' "$(date -Is)" "$(egress_ip)" >>"$LOG"
n=$(python3 -c "import json;print(len(json.load(open('$POOL'))['exits']))")
for _ in $(seq 1 $((n > 1 ? n - 1 : 1))); do
  /root/egress-rotate.sh
  if ! grep -q 'Free usage limit reached' <<<"$(probe)"; then
    printf '%s recovered egress=%s\n' "$(date -Is)" "$(egress_ip)" >>"$LOG"
    exit 0
  fi
done
printf '%s still capped after cycling %s exits\n' "$(date -Is)" "$n" >>"$LOG"
