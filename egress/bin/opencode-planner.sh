#!/bin/bash
# Constant planner tick: runs the `planner` agent on a free model against the live state.
# Continuous (one stable session) + archived so it never clutters the session list.
set -u
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export HOME=${HOME:-/root}
LOG=/root/opencode-plan.log
PLAN=/root/opencode-plan.md
SID=ses_planner

prompt="Planner tick $(date -Is). Do the tick now: inspect state, rewrite ${PLAN}, append one line to ${LOG}, then reply with at most 15 lines."
out=$(timeout 300 /usr/local/bin/opencode run --agent planner --session "$SID" --archived --auto "$prompt" 2>&1 | sed 's/\x1b\[[0-9;]*m//g')
rc=$?
{
  printf '%s rc=%s egress=%s\n' "$(date -Is)" "$rc" "$(curl -s --max-time 8 -x http://127.0.0.1:8898 https://api.ipify.org 2>/dev/null)"
  printf '%s\n---\n' "$out"
} >> "$LOG"
