import { Plugin } from "@opencode/plugin"
import { spawn } from "node:child_process"
import { appendFileSync } from "node:fs"

// On a free-message limit: cycle mobile data, wait for the network, then
// prompt the same session to continue. One attempt per 60s to avoid loops.
const LIMIT = /free usage limit reached|used today['’]?s free messages/i
const NET_CYCLE = `${process.env.HOME}/bin/net-cycle`
const LOG = `${process.env.HOME}/logs/limit-net-toggle.log`
const COOLDOWN_MS = 60_000
const CONTINUE_TEXT = "Continue from where you left off."

function log(message: string) {
  try {
    appendFileSync(LOG, `${new Date().toISOString()} ${message}\n`)
  } catch {}
}

export default Plugin.define({
  id: "limit-net-toggle",
  setup(ctx) {
    const controller = new AbortController()
    let last = 0

    const recover = async (sessionID: string) => {
      const now = Date.now()
      if (now - last < COOLDOWN_MS) return
      last = now
      log(`limit on ${sessionID}; cycling data`)
      // net-cycle itself waits up to 15s for the network before exiting.
      const ok = await new Promise<boolean>((resolve) => {
        const child = spawn(NET_CYCLE, ["data"], { stdio: "ignore", env: process.env })
        child.on("error", () => resolve(false))
        child.on("close", (code) => resolve(code === 0))
      })
      log(`data cycle ${ok ? "ok" : "failed"}`)
      if (!ok) return
      try {
        await ctx.session.prompt({ sessionID, text: CONTINUE_TEXT, resume: true })
        log(`continued ${sessionID}`)
      } catch (error) {
        log(`continue failed: ${String(error)}`)
      }
    }

    void (async () => {
      for await (const event of ctx.event.subscribe({
        types: ["session.text.ended", "session.step.failed", "session.execution.failed"],
        signal: controller.signal,
      })) {
        const data = event.data as any
        const text = [data?.text, data?.error?.message, JSON.stringify(data?.error ?? {})]
          .filter(Boolean)
          .join(" ")
        if (LIMIT.test(text) && typeof data?.sessionID === "string") {
          void recover(data.sessionID)
        }
      }
    })()
    return () => controller.abort()
  },
})
