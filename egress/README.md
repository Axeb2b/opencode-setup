# opencode-unlimited-vps

Make **opencode's free models usable on a VPS** by moving model egress off the
VPS IP, and keep it working with an auto-rotate guard.

## Why

opencode's free tier (`opencode/*-free`, e.g. `opencode/deepseek-v4.1-flash-free`)
answers `Error: Free usage limit reached. Connect a provider or subscribe to
OpenCode Go to keep going, or switch models.` when the request leaves from an IP
that already burned the free quota. The cap is **per egress IP**, not per
account — proven A/B on 2026-11-28: through the bridge the same model answered
`OK`; direct it returned the cap.

So: point the model egress at a local bridge whose upstream is an SSH SOCKS
tunnel to another host. The VPS IP stays clean, and an exit-rotation hook moves
the egress again if a limit is still hit.

```
opencode daemon ──HTTPS_PROXY──▶ 127.0.0.1:8898 (proxy-bridge.py)
                                        │  exit chosen PER CONNECTION from /root/egress.json
                                        ├─ kind=socks5 ──▶ 127.0.0.1:1080 (ssh -D) ──▶ EXIT_HOST
                                        └─ kind=direct ──▶ the VPS IP
```

## Layout

| path | what |
|---|---|
| `bin/proxy-bridge.py` | local HTTP CONNECT proxy; reads the exit from `/root/egress.json` per connection (no restart to switch) |
| `bin/egress.json` | exit pool `{active, exits:[{name,kind:socks5\|direct,host,port}]}` |
| `bin/egress-rotate.sh` | advance `active` to the next exit, log + verify the new egress IP |
| `bin/egress-watch.sh` | trigger hook: probe the free model, on the cap rotate until it answers again |
| `bin/daemon-reproxied.sh` | restart the opencode daemon *with* the proxy env (see race below) |
| `systemd/opencode-socks-tunnel.service` | `ssh -N -D 127.0.0.1:1080 EXIT_HOST` |
| `systemd/opencode-egress-bridge.service` (+`.d/after-tunnel.conf`) | run the bridge, ordered after the tunnel |
| `systemd/opencode-egress-watch.{service,timer}` | run the guard every 2 min |
| `systemd/opencode.service.d/proxy.conf` | proxy env for the opencode unit |
| `profile/opencode-proxy.sh` | same env for login shells |
| `config/` | free-first model config + `apply-models.sh` |

## Install

```bash
EXIT_HOST=root@203.0.113.10 EXIT_KEY=/root/.ssh/id_ed25519_wsng_admin \
  sudo -E bash install.sh            # add --apply-models to also switch to free-first models
```

Then, once, make the **live** daemon proxied:

```bash
setsid nohup bash /root/daemon-reproxied.sh &     # kills+restarts the daemon; re-run until RESULT=PROXIED
```

### The daemon race (important)

`opencode run` talks to one shared `opencode serve --service` daemon, and **the
daemon** makes the model HTTP calls — so a proxy exported in your shell does
nothing. A proxied daemon is required. The systemd unit's daemon carries the
drop-in env, but a login session can respawn its own un-proxied daemon first, so
`daemon-reproxied.sh` starts one itself, in the same breath as the kill, and
verifies `/proc/<pid>/environ`. Wrapped in `setsid` because killing the daemon
interrupts whatever turn is running.

## Guard

`opencode-egress-watch.timer` probes the free model every 2 min. On the cap it
rotates to the next exit and retries until one answers, logging to
`/root/egress-watch.log`. `opencode/models` config keeps `[free, nvidia]`
fallback chains, so even a fully capped pool keeps working on the paid model.

## Verify

```bash
curl -s -x http://127.0.0.1:8898 https://api.ipify.org      # exit IP, not the VPS IP
tr '\0' '\n' < /proc/$(python3 -c "import json;print(json.load(open('/root/.local/state/opencode/service.json'))['pid'])" )/environ | grep -i proxy
opencode run --auto -m opencode/deepseek-v4.1-flash-free "Reply with exactly: OK"
systemctl --failed
```

## Revert

```bash
systemctl disable --now opencode-egress-watch.timer opencode-egress-bridge.service
rm -f /etc/systemd/system/opencode.service.d/proxy.conf /etc/systemd/system/opencode-egress-bridge.service.d/after-tunnel.conf ... && systemctl daemon-reload
```

## Caveats

- Needs an exit host that accepts your key (`EXIT_HOST`/`EXIT_KEY`). Add more
  `socks5` entries to `/root/egress.json` to widen rotation.
- bun (opencode's runtime) rejects `socks5://`/`socks5h://` proxy URLs — hence
  the plain-HTTP bridge in front of the SOCKS tunnel.
- The bridge binds `127.0.0.1` only; no secrets are stored in this repo.
- Free-tier terms can change; the fallback chain keeps things running.

## Constant planner + hooks
- `agents/planner.md` (primary, free model) + `opencode-planner.timer` (every 15 min) -> an autonomous tick that
  rewrites `/root/opencode-plan.md` and appends `/root/opencode-plan.log`. Continuous: one stable archived session.
- `agents/judge.md` + `/judge` command -> verdict/confidence/counter-argument/smallest-change, read-only.
- `bin/opencode-daemon-guard.sh` + `opencode-daemon-guard.timer` (every 2 min) -> HOOK: if the shared daemon ever
  respawns without the proxy env, it restarts it proxied (tunnel/bridge/watch units stay authoritative).
- `bin/egress-watch.sh` (already installed) -> HOOK: on a free-model refusal it walks the free model list and only
  then rotates exits, logging everything to `/root/egress-watch.log`.
