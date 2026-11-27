#!/bin/bash
# Hook: keep the shared opencode daemon proxied. If it ever respawns without the egress
# proxy env (session-scoped respawn wins the race), restart it proxied via the bridge.
set -u
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export HOME=${HOME:-/root}
LOG=/root/egress-watch.log
SJ=/root/.local/state/opencode/service.json
P=http://127.0.0.1:8898

[ -f "$SJ" ] || exit 0
pid=$(python3 -c "import json;print(json.load(open('$SJ')).get('pid') or '')" 2>/dev/null)
[ -n "${pid:-}" ] || exit 0
kill -0 "$pid" 2>/dev/null || exit 0
tr '\0' '\n' < "/proc/$pid/environ" 2>/dev/null | grep -q '^HTTPS_PROXY=' && exit 0

echo "$(date -Is) guard: daemon $pid un-proxied -> reproxy" >> "$LOG"
fuser -k 49374/tcp 2>/dev/null
for _ in $(seq 1 10); do ss -ltn 2>/dev/null | grep -q ':49374' || break; sleep 0.3; done
env HTTPS_PROXY=$P HTTP_PROXY=$P ALL_PROXY=$P https_proxy=$P http_proxy=$P \
    NO_PROXY=127.0.0.1,localhost,::1 no_proxy=127.0.0.1,localhost,::1 \
    setsid nohup /usr/local/bin/opencode serve --service >>/root/oc-daemon.log 2>&1 &
sleep 3
np=$(python3 -c "import json;print(json.load(open('$SJ')).get('pid') or '')" 2>/dev/null)
if tr '\0' '\n' < "/proc/${np:-0}/environ" 2>/dev/null | grep -q '^HTTPS_PROXY='; then
  echo "$(date -Is) guard: pid=$np PROXIED" >> "$LOG"
else
  echo "$(date -Is) guard: pid=${np:-none} still un-proxied" >> "$LOG"
fi
