#!/bin/bash
# Advance the egress exit (IP) used by the bridge. No daemon restart: the bridge
# re-reads /root/egress.json for every new connection.
set -u
F=/root/egress.json
LOG=/root/egress-watch.log
read -r cur n <<<"$(python3 -c "import json;d=json.load(open('$F'));print(d['active'],len(d['exits']))")"
new=$(( (cur + 1) % n ))
python3 - "$F" "$new" <<'PY'
import json, sys, os
f, new = sys.argv[1], int(sys.argv[2])
d = json.load(open(f)); d['active'] = new
t = f + '.tmp'; json.dump(d, open(t, 'w')); os.replace(t, f)
PY
name=$(python3 -c "import json;d=json.load(open('$F'));print(d['exits'][d['active']]['name'])")
ip=$(curl -s --max-time 12 -x http://127.0.0.1:8898 https://api.ipify.org)
printf '%s rotate: %s -> %s (%s) egress=%s\n' "$(date -Is)" "$cur" "$new" "$name" "${ip:-?}" | tee -a "$LOG"
