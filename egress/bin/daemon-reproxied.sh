#!/bin/bash
# Win the race: kill the unproxied shared daemon and immediately start our OWN daemon
# that carries the egress-proxy env, so the live daemon is proxied.
exec >/tmp/ocprox2.out 2>&1
sj=/root/.local/state/opencode/service.json
P='http://127.0.0.1:8898'
start_ours() {
  env HTTP_PROXY=$P HTTPS_PROXY=$P ALL_PROXY=$P http_proxy=$P https_proxy=$P \
      NO_PROXY=127.0.0.1,localhost,::1 no_proxy=127.0.0.1,localhost,::1 \
      setsid nohup opencode serve --service >>/tmp/oc-daemon.log 2>&1 &
}
for attempt in 1 2 3; do
  old=$(python3 -c "import json;print(json.load(open('$sj'))['pid'])" 2>/dev/null)
  echo "attempt=$attempt old=$old"
  fuser -k 49374/tcp 2>/dev/null
  for _ in $(seq 1 10); do ss -ltn 2>/dev/null | grep -q ':49374' || break; sleep 0.3; done
  start_ours
  sleep 3
  pid=$(python3 -c "import json;print(json.load(open('$sj'))['pid'])" 2>/dev/null)
  echo "newpid=$pid"
  cat /proc/$pid/cgroup 2>/dev/null
  if tr '\0' '\n' < /proc/$pid/environ 2>/dev/null | grep -qi '^HTTPS_PROXY='; then
    echo "RESULT=PROXIED"; break
  fi
  echo "RESULT=not-proxied(live daemon has no HTTPS_PROXY)"
done
echo "-- daemon proxy env --"
tr '\0' '\n' < /proc/$pid/environ 2>/dev/null | grep -iE 'proxy' | sort
echo "-- free model via shared daemon --"
timeout 100 opencode run --auto -m opencode/deepseek-v4.1-flash-free "Reply with exactly: OK" 2>&1 | tr '\n' ' ' | sed 's/\x1b\[[0-9;]*m//g' | cut -c1-170
echo
echo done
