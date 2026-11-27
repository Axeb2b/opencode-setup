#!/usr/bin/env bash
# Portable one-command install of this OpenCode agent setup.
#
#   bash setup.sh                 # install into ~/.config/opencode
#   bash setup.sh --dry-run       # print actions, change nothing
#   bash setup.sh --skip-opencode # config only, do not install the CLI
#   bash setup.sh --termux-extras # also install Termux-only plugins
#
# Works from a git clone or piped:
#   OPENCODE_SETUP_REPO=Axeb2b/opencode-setup bash <(curl -fsSL https://raw.githubusercontent.com/Axeb2b/opencode-setup/main/setup.sh)
#
# Env: OPENCODE_MODEL (default opencode/deepseek-v4.1-flash-free),
#      OPENCODE_SETUP_REPO, OPENCODE_SETUP_BRANCH (default main).

set -euo pipefail

REPO="${OPENCODE_SETUP_REPO:-}"
BRANCH="${OPENCODE_SETUP_BRANCH:-main}"
MODEL="${OPENCODE_MODEL:-opencode/deepseek-v4.1-flash-free}"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
DRY=0 SKIP_OC=0 TERMUX_EXTRAS=0
BACKUP=""

say() { printf '%s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }
run() { if [ "$DRY" = 1 ]; then say "+ $*"; else "$@"; fi; }
esc() { printf '%s' "$1" | sed 's/[&#]/\\&/g'; }

usage() {
  cat <<'EOF'
usage: bash setup.sh [--dry-run] [--skip-opencode] [--termux-extras]

  --dry-run         print every action, change nothing
  --skip-opencode   config only; do not install/upgrade the CLI
  --termux-extras   also install Termux-only plugins

env: OPENCODE_MODEL (default opencode/deepseek-v4.1-flash-free)
     OPENCODE_SETUP_REPO=Axeb2b/opencode-setup (required when piped via curl)
     OPENCODE_SETUP_BRANCH (default main)
EOF
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY=1 ;;
    --skip-opencode) SKIP_OC=1 ;;
    --termux-extras) TERMUX_EXTRAS=1 ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown option: $arg" ;;
  esac
done

# --- dependencies -----------------------------------------------------------
if ! have curl; then
  if have apt-get && [ "$(id -u)" = 0 ]; then
    run apt-get update
    run apt-get install -y curl
  else
    die "curl is required: apt-get install -y curl"
  fi
fi
have tar || die "tar is required"

# --- locate payload (clone, or download the repo) ---------------------------
src="${BASH_SOURCE[0]:-}"
here=""
if [ -n "$src" ] && [ -f "$src" ]; then
  here="$(cd "$(dirname "$src")" && pwd)"
fi
payload="$here/setup/payload"
tmp=""
if [ ! -f "$payload/opencode.json" ]; then
  [ -n "$REPO" ] || die "run from a clone, or set OPENCODE_SETUP_REPO=Axeb2b/opencode-setup"
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  say "downloading $REPO@$BRANCH"
  curl -fsSL "https://codeload.github.com/$REPO/tar.gz/refs/heads/$BRANCH" | tar -xz -C "$tmp"
  here="$(find "$tmp" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  payload="$here/setup/payload"
fi
[ -f "$payload/opencode.json" ] || die "payload missing: $payload"
[ -f "$here/AGENTS.md" ] || die "AGENTS.md missing next to setup.sh"

# --- opencode CLI -----------------------------------------------------------
orig_path="$PATH"
if ! have opencode; then
  if [ "$SKIP_OC" = 1 ] || [ "$DRY" = 1 ]; then
    say "note: opencode CLI not found (skipped)"
  else
    say "installing opencode CLI"
    sh -c 'curl -fsSL https://opencode.ai/install | bash'
    export PATH="$HOME/.opencode/bin:$HOME/bin:$PATH"
    have opencode || die "opencode installed but not on PATH; add ~/.opencode/bin to PATH"
    case ":$orig_path:" in
      *":$HOME/.opencode/bin:"*) ;;
      *) say "note: add OpenCode to PATH: export PATH=\"\$HOME/.opencode/bin:\$PATH\"" ;;
    esac
  fi
fi

# --- backup + copy ----------------------------------------------------------
if [ -d "$CONFIG" ]; then
  BACKUP="$CONFIG.bak-$(date +%Y%m%d-%H%M%S)"
  say "backing up $CONFIG -> $BACKUP"
  run cp -a "$CONFIG" "$BACKUP"
fi

run mkdir -p "$CONFIG/agents" "$CONFIG/command" "$CONFIG/plugins" "$CONFIG/skills"

say "installing AGENTS.md, config, agents, commands, plugins, skills"
run cp "$here/AGENTS.md" "$CONFIG/AGENTS.md"
run cp "$payload/cli.json" "$payload/dcp.jsonc" "$payload/oh-my-opencode-slim.json" \
  "$payload/model-fallback.v2.json" "$CONFIG/"
run cp -R "$payload/agents/." "$CONFIG/agents/"
run cp -R "$payload/commands/." "$CONFIG/command/"
run cp -R "$payload/plugins/." "$CONFIG/plugins/"
run tar -xzf "$payload/skills.tar.gz" -C "$CONFIG/skills"

if [ "$DRY" = 1 ]; then
  say "+ write $CONFIG/opencode.json"
else
  sed -e "s|__CONFIG_DIR__|$(esc "$CONFIG")|g" \
      -e "s|opencode/deepseek-v4.1-flash-free|$(esc "$MODEL")|g" \
      "$payload/opencode.json" > "$CONFIG/opencode.json"
  for f in oh-my-opencode-slim.json model-fallback.v2.json; do
    sed "s|opencode/deepseek-v4.1-flash-free|$(esc "$MODEL")|g" "$CONFIG/$f" > "$CONFIG/$f.tmp"
    mv "$CONFIG/$f.tmp" "$CONFIG/$f"
  done
fi

# --- optional MCP servers, only when their CLI exists -----------------------
mcp_add() {
  name="$1" cmd="$2"
  have "$cmd" || return 0
  if [ "$DRY" = 1 ]; then say "+ enable MCP server: $name ($cmd)"; return 0; fi
  if have python3; then
    python3 - "$CONFIG/opencode.json" "$name" "$cmd" <<'PY'
import json, sys
path, name, cmd = sys.argv[1], sys.argv[2], sys.argv[3]
with open(path) as f:
    cfg = json.load(f)
cfg.setdefault("mcp", {}).setdefault("servers", {})[name] = {
    "type": "local",
    "command": [cmd, "mcp"],
}
with open(path, "w") as f:
    json.dump(cfg, f, indent=2)
    f.write("\n")
PY
    say "enabled MCP server: $name"
  else
    say "note: python3 missing; add the $name MCP server to opencode.json manually"
  fi
}
mcp_add rea rea
mcp_add craft-anything craft-anything-cli

# --- optional Termux-only plugins ------------------------------------------
if [ "$TERMUX_EXTRAS" = 1 ]; then
  case "${PREFIX:-}" in
    *com.termux*) run cp -R "$here/setup/extras/termux/plugins/." "$CONFIG/plugins/" ;;
    *) say "note: --termux-extras ignored (not Termux)" ;;
  esac
fi

# --- validate ---------------------------------------------------------------
if [ "$DRY" = 0 ] && have python3; then
  for f in opencode.json cli.json oh-my-opencode-slim.json model-fallback.v2.json; do
    python3 -m json.tool "$CONFIG/$f" >/dev/null || die "invalid JSON: $CONFIG/$f"
  done
  say "config JSON valid"
fi

skills=$(find "$CONFIG/skills" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l | tr -d ' ')
say ""
say "done. config: $CONFIG"
say "skills: $skills"
if [ -n "$BACKUP" ]; then
  if [ "$DRY" = 1 ]; then say "backup (dry run): $BACKUP"; else say "backup: $BACKUP"; fi
fi
say ""
say "next:"
say "  1. opencode auth login   # add a provider (nothing is copied from the old machine)"
say "  2. opencode              # first start installs plugins from npm"
if [ "$DRY" = 1 ]; then say "   (dry run: nothing was changed)"; fi
