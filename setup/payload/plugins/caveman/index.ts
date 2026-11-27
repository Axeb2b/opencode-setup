import { Plugin } from "@opencode/plugin";
// Per-request injection kept tiny; rides every call.
const X = { lite: "articles allowed", full: "", ultra: "drop conjunctions when clear; one word when enough" };
export default Plugin.define({
  id: "caveman-display",
  setup(ctx) {
    ctx.session.hook("context", (y) => {
      try {
        const m = String(process.env.CAVEMAN_LEVEL || "full").toLowerCase();
        y?.system?.(`## Caveman: ${m.toUpperCase()}\n`
          + "- exact: payloads, URLs, paths, ids, numbers, code, APIs, errors\n"
          + "- no bullets, semicolons, dashes; no filler, pleasantries, hedges, meta\n"
          + `- active verbs, present tense; drop articles${X[m] ? "; " + X[m] : ""}\n`
          + "- clear prose for security, irreversible actions, ambiguity\n"
          + "Tail: cut filler and recap.");
      } catch (e) { console.log("caveman: inject failed", String(e)); }
    });
  },
});
