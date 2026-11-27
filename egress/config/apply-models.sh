#!/bin/bash
# Switch opencode to the free model first, with the paid nvidia model as the fallback.
# Purely a config rewrite: no service is restarted, so in-flight work survives.
# Backups land in /opt/wsng-backups/opencode-cost-<stamp>/ (falls back to /root).
set -u
FREE=opencode/deepseek-v4.1-flash-free
PAID=nvidia/minimaxai/minimax-m3.1-flash
CFG=/root/.config/opencode
STAMP="$(date +%Y%m%d-%H%M%S)"
BAK=/opt/wsng-backups/opencode-cost-$STAMP
mkdir -p "$BAK" 2>/dev/null || { BAK=/root/opencode-cost-$STAMP; mkdir -p "$BAK"; }
cp -p "$CFG/oh-my-opencode-slim.json" "$CFG/model-fallback.v2.json" "$CFG/opencode.json" "$BAK/" 2>/dev/null
mkdir -p "$BAK/agents" && cp -p "$CFG"/agents/*.md "$BAK/agents/" 2>/dev/null
echo "backup=$BAK"

python3 - "$CFG" "$FREE" "$PAID" <<'PY'
import json, sys, glob, re
cfg, free, paid = sys.argv[1], sys.argv[2], sys.argv[3]

p = f"{cfg}/oh-my-opencode-slim.json"
d = json.load(open(p))
for role in d.get("presets", {}).get("custom", {}):
    d["presets"]["custom"][role]["model"] = free
json.dump(d, open(p, "w"), indent=2)
print("preset_roles=" + ",".join(d["presets"]["custom"]))

p = f"{cfg}/model-fallback.v2.json"
d = json.load(open(p))
n = 0
for name, entry in d.get("agents", {}).items():
    entry["chain"] = [{"model": free}, {"model": paid}]; n += 1
json.dump(d, open(p, "w"), indent=2)
print(f"fallback_agents={n}")

p = f"{cfg}/opencode.json"
d = json.load(open(p)); d["small_model"] = free
json.dump(d, open(p, "w"), indent=2)
print("small_model=" + d["small_model"])

k = 0
for f in glob.glob(f"{cfg}/agents/*.md"):
    t = open(f).read()
    t2 = re.sub(r"(?m)^model:.*$", f"model: {free}", t, count=1)
    if t2 != t: open(f, "w").write(t2); k += 1
print(f"agent_md_updated={k}")
PY

for f in oh-my-opencode-slim.json model-fallback.v2.json opencode.json; do
  python3 -c "import json;json.load(open('$CFG/$f'))" && echo "json_ok=$f"
done
echo "note: a new daemon start picks this up (run /root/daemon-reproxied.sh); no service restarted."
