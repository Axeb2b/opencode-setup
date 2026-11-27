#!/bin/bash
# Install the opencode-unlimited-vps stack (egress tunnel + bridge + guard).
# Idempotent. Run as root. Existing configs are backed up, never silently clobbered.
#
#   EXIT_HOST=root@203.0.113.10 EXIT_KEY=/root/.ssh/id_ed25519_wsng_admin sudo -E bash install.sh [--apply-models]
set -euo pipefail

EXIT_HOST="${EXIT_HOST:-root@216.107.138.49}"
EXIT_KEY="${EXIT_KEY:-/root/.ssh/id_ed25519_wsng_admin}"
DIR="$(cd "$(dirname "$0")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
[ "$(id -u)" = 0 ] || { echo "run as root"; exit 1; }
[ -f "$EXIT_KEY" ] || echo "warn: $EXIT_KEY not found (tunnel will fail until it exists)"

echo "== scripts -> /root =="
install -m 755 "$DIR/bin/proxy-bridge.py"     /root/proxy-bridge.py
install -m 755 "$DIR/bin/egress-rotate.sh"    /root/egress-rotate.sh
install -m 755 "$DIR/bin/egress-watch.sh"     /root/egress-watch.sh
install -m 755 "$DIR/bin/daemon-reproxied.sh" /root/daemon-reproxied.sh
[ -f /root/egress.json ] || install -m 644 "$DIR/bin/egress.json" /root/egress.json

echo "== units =="
install -m 644 "$DIR/systemd/opencode-socks-tunnel.service"        /etc/systemd/system/
install -m 644 "$DIR/systemd/opencode-egress-bridge.service"       /etc/systemd/system/
install -m 644 "$DIR/systemd/opencode-egress-watch.service"        /etc/systemd/system/
install -m 644 "$DIR/systemd/opencode-egress-watch.timer"          /etc/systemd/system/
mkdir -p /etc/systemd/system/opencode-egress-bridge.service.d /etc/systemd/system/opencode.service.d
install -m 644 "$DIR/systemd/opencode-egress-bridge.service.d/after-tunnel.conf" /etc/systemd/system/opencode-egress-bridge.service.d/
install -m 644 "$DIR/systemd/opencode.service.d/proxy.conf"                      /etc/systemd/system/opencode.service.d/
install -m 644 "$DIR/profile/opencode-proxy.sh"                    /etc/profile.d/opencode-proxy.sh

# point the tunnel at this host/key without editing the unit by hand
sed -i "s#-i /root/\.ssh/[^ ]*#-i ${EXIT_KEY}#; s#root@[^ ]*#${EXIT_HOST}#" \
  /etc/systemd/system/opencode-socks-tunnel.service

python3 -m py_compile /root/proxy-bridge.py
bash -n /root/egress-rotate.sh && bash -n /root/egress-watch.sh && bash -n /root/daemon-reproxied.sh

systemctl daemon-reload
systemctl enable --now opencode-socks-tunnel.service opencode-egress-bridge.service opencode-egress-watch.timer

if [ "${1:-}" = "--apply-models" ]; then
  bash "$DIR/config/apply-models.sh"
fi

echo
echo "installed. tunnel=$EXIT_HOST key=$EXIT_KEY"
echo "next: setsid nohup bash /root/daemon-reproxied.sh &      # make the LIVE daemon proxied (expect RESULT=PROXIED)"
echo "verify: curl -s -x http://127.0.0.1:8898 https://api.ipify.org"
