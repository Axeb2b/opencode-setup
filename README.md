# OpenCode agent setup — one-command portable install

Clones this agent setup onto any machine: config, workflow, agents, commands,
plugins, skills, MCP wiring and `AGENTS.md`. Tested with OpenCode **v2.4.2**.
No auth, keys or secrets are included.

## Install

From a clone (recommended):

```bash
git clone https://github.com/Axeb2b/opencode-setup.git
cd opencode-setup && bash setup.sh
```

One-liner (after pushing the repo):

```bash
OPENCODE_SETUP_REPO=Axeb2b/opencode-setup bash <(curl -fsSL https://raw.githubusercontent.com/Axeb2b/opencode-setup/main/setup.sh)
```

Then:

```bash
opencode auth login   # add your provider on this machine
opencode              # first start installs the npm plugins
```

## What gets installed

| Path | Content |
|---|---|
| `~/.config/opencode/AGENTS.md` | full agent operating manual (workflow, safety, skills map) |
| `~/.config/opencode/opencode.json` | default agent, plugins, permissions, tool output, compaction |
| `~/.config/opencode/agents/` | 10 agent definitions (orchestrator helpers, rea, craft, learner, toolsmith…) |
| `~/.config/opencode/command/` | 16 slash commands (`/plan`, `/review`, `/audit`, `/web`, `/craft`…) |
| `~/.config/opencode/plugins/` | local plugins: `caveman`, `time-stamp` |
| `~/.config/opencode/skills/` | 70 skills (design, security, testing, reverse engineering, ops…) |
| `oh-my-opencode-slim.json` | agent/model presets |
| `model-fallback.v2.json` | per-agent fallback chains |
| `dcp.jsonc`, `cli.json` | context pruning and TUI settings |

Plugins listed in `opencode.json` (ponytail, openslimedit, snip, dcp,
oh-my-opencode-slim, ssh, model-fallback) are installed from npm by OpenCode on
first start.

## Requirements

- Linux (Debian/Ubuntu and others), macOS, Termux/Android, or WSL.
- `bash`, `curl`, `tar`. `python3` is optional and only used to merge MCP
  servers that are actually installed.
- The OpenCode CLI is installed automatically if missing
  (`curl -fsSL https://opencode.ai/install | bash`). Use `--skip-opencode` to
  keep the existing install.
- Node/Chrome are only needed by individual skills that say so
  (e.g. `design-taste-frontend`); the base setup does not need them.

## Flags and env

```text
--dry-run         print every action, change nothing
--skip-opencode   config only; do not install/upgrade the CLI
--termux-extras   also install Termux-only plugins (limit-net-toggle)
-h, --help
```

```text
OPENCODE_MODEL=provider/model       default: opencode/deepseek-v4.1-flash-free
OPENCODE_SETUP_REPO=owner/repo      required when piped via curl
OPENCODE_SETUP_BRANCH=main
```

`OPENCODE_MODEL` rewrites the model in `oh-my-opencode-slim.json`,
`model-fallback.v2.json` and `small_model`. Run
`opencode models` first to see what your provider offers.

## Portability notes

- No absolute Termux paths are installed. The old `rea` MCP block had hardcoded
  `/data/data/...` paths; it is replaced by a minimal `["rea","mcp"]` entry
  added only when `rea` is on `PATH`.
- `craft-anything` is added the same way, only when `craft-anything-cli` exists.
  Install the CLI and re-run `setup.sh` to pick it up.
- Skills that depend on host tools (Chrome, ffmpeg, adb, Ghidra) degrade
  gracefully; their instructions say what they need.
- Termux-only plugins are kept in `setup/extras/termux/` and are never
  installed on a VPS.

## Backup and rollback

Every run copies the existing config to
`~/.config/opencode.bak-YYYYmmdd-HHMMSS` before writing. To roll back:

```bash
rm -rf ~/.config/opencode
mv ~/.config/opencode.bak-<stamp> ~/.config/opencode
```

Skills are extracted over the existing directory (merge); the backup still
holds the previous copy.

## Repo layout

```text
setup.sh                  installer (clone or curl)
AGENTS.md                 global agent manual, installed by setup.sh
setup/payload/            config, agents, commands, plugins, skills.tar.gz
setup/extras/termux/      opt-in Termux plugins
```

## Verify an install

```bash
opencode --version
python3 -m json.tool ~/.config/opencode/opencode.json >/dev/null && echo config ok
find ~/.config/opencode/skills -name SKILL.md | wc -l
opencode
```

If a plugin fails to load, restart OpenCode once so npm finishes installing,
then check `~/.local/share/opencode/log/`.

## Free models on a VPS (`egress/`)

opencode's free models are capped **per egress IP**, so on a VPS they answer
`Error: Free usage limit reached...`. `egress/` installs the fix used by
`opencode-unlimited-vps`: an SSH SOCKS tunnel as the exit, a local HTTP-CONNECT
bridge (`127.0.0.1:8898`) that opencode can use (`bun` rejects `socks5://` URLs),
exit rotation, and a 2-minute guard that rotates the egress when the cap hits.
It also switches the models to free-first with the paid nvidia model as fallback.

```bash
EXIT_HOST=root@203.0.113.10 EXIT_KEY=/root/.ssh/id_ed25519_wsng_admin \
  sudo -E bash egress/install.sh --apply-models
setsid nohup bash /root/daemon-reproxied.sh &     # make the live daemon proxied; expect RESULT=PROXIED
```

The `setup/payload/*.json` here are refreshed from that machine (free-first
fallback chains), so a fresh install already prefers the free model. See
`egress/README.md`; upstream: `Axeb2b/opencode-unlimited-vps`.
