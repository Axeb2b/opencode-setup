# config/

These three files mirror a working `/root/.config/opencode/` (no secrets):

- `model-fallback.v2.json` — per-agent fallback chains = `[free, nvidia]`
  (chain order is what the fallback plugin tries when a model fails/caps).
- `oh-my-opencode-slim.json` — active preset `custom`, every role pinned to the
  free model.
- `opencode.json` — reference: `small_model` = the free model, and the plugin
  list this setup was validated with.

The fallback chain alone only fires on failure, so to actually *use* the free
model the agents must point at it. That is what `apply-models.sh` does:

```bash
bash config/apply-models.sh
```

It backs up the current config, rewrites the preset roles, every `agents/*.md`
`model:` line, the 19 fallback chains and `small_model` to the free id, then
validates the JSON. Models take effect on the next daemon start
(`setsid nohup bash /root/daemon-reproxied.sh &`).

Cost model: free first; if the free tier caps or breaks, the chain falls back to
`nvidia/minimaxai/minimax-m3.1-flash` (paid) — so nothing stops working.
