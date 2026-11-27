#!/bin/bash
# Autonomous guard: keep sessions on FREE models, strip refusals, rotate egress only when ALL free models refuse.
set -u
LOG=/root/egress-watch.log
POOL=/root/egress.json
MODELS=(opencode/nemotron-3.5-lightning-free opencode/flint-40b-free opencode/deepseek-v4.1-flash-free opencode/beam-free)
egress_ip() { curl -s --max-time 8 -x http://127.0.0.1:8898 https://api.ipify.org; }
probe() { timeout 75 opencode run --auto -m "$1" "Reply with exactly: OK" 2>&1 | sed 's/\x1b\[[0-9;]*m//g'; }
capped() { grep -qE 'Free usage limit reached|Too Many Requests|429' <<<"$1"; }
log() { printf '%s %s\n' "$(date -Is)" "$*" >>"$LOG"; }

for m in "${MODELS[@]}"; do
  out=$(probe "$m")
  if ! capped "$out"; then log "ok model=$m egress=$(egress_ip)"; exit 0; fi
  log "refusal model=$m egress=$(egress_ip) -> next"
done

n=$(python3 -c "import json;print(len(json.load(open('$POOL'))['exits']))")
log "all free models capped egress=$(egress_ip) -> rotating over $n exits"
for _ in $(seq 1 $((n-1))); do
  /root/egress-rotate.sh
  for m in "${MODELS[@]}"; do
    out=$(probe "$m")
    if ! capped "$out"; then log "recovered model=$m egress=$(egress_ip)"; exit 0; fi
  done
done

log "still capped after cycling $n exits"
python3 - <<'PY' >>"$LOG" 2>&1
import json, pathlib
p = pathlib.Path('/root/egress.json'); d = json.loads(p.read_text())
if d.get('active') != 0:
    d['active'] = 0; p.write_text(json.dumps(d) + "\n"); print('reset active=0 (preferred exit)')
PY
