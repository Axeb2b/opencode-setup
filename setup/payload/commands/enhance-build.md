---
description: Execute an approved enhance spec (writes files; re-verifies targets first)
agent: general
subagent: false
---

Execute the approved specification below, or compile one first if you were given a rough
request instead of a spec.

Input handling:
- A path to a spec file -> read it, then execute.
- A full spec (Objective / Scope & Targets / Execution Plan / Verification) -> execute it.
- A rough request -> compile it with the `/enhance` rules first, print the spec, and STOP
  for approval. Only continue in the same run when the input starts with `--yes`.
- `--dry-run` -> print the spec plus every command you would run. Change nothing.

Preconditions, check before the first edit. Stop and report if any fails:
- Every target in Scope & Targets exists. Never substitute a neighbouring file or invent one.
- You are authorised to modify these targets and this environment.
- The Verification commands are runnable here, with the tools actually installed.

Execution:
- Follow the Execution Plan in order. Keep a todo list and update it as you go.
- After each step, run the smallest check that proves it landed. Do not batch steps and
  validate at the end.
- No scope expansion: no opportunistic refactors, dependency bumps, renames, or formatting
  sweeps outside the spec.
- If a step fails twice, stop. Report the failure and the exact state left behind rather
  than improvising a different approach.

Final report: steps completed, files changed, the verification command with its real
output, deviations from the spec, and anything you could not verify.

Spec or request:
$ARGUMENTS
