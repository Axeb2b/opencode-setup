---
description: Compile a rough prompt into a verifiable engineering spec (read-only, no execution)
---

Compile the raw request below into an execution spec. This is a planning pass: do not
edit files, run builds, install anything, or start implementing. Read-only inspection of
the repo is allowed and expected — resolve as much as you can before writing.

Rules:
- Ground every path, symbol, and command in what you actually found. Never invent files.
- If a target cannot be located, write `DISCOVER_FIRST` and give the exact command that
  would resolve it.
- Prefer the smallest change that fully satisfies the objective; add no unrequested scope.
- If a decision belongs to the user, list it under **Blocking questions** (max 3) instead
  of guessing.
- Output only the sections below. No preamble, no restating the request, max ~40 lines.

## Objective
One sentence: the exact deliverable, and the condition that makes it done.

## Scope & Targets
Files / modules / endpoints in play, each with evidence (`path:line` or the search hit that
found it). Mark unknown paths `DISCOVER_FIRST`. State explicitly what is NOT touched.

## Constraints & Edge Cases
Observed runtime and tool versions, error handling, security and permission checks,
compatibility, data migration, and how to roll back.

## Execution Plan
Numbered atomic steps. Each step: action -> target -> expected result. No step may rest on
an unnamed assumption.

## Verification
Exact commands with expected exit code or output fragment, plus any test that proves
completion. "It works" is not verification.

## Blocking questions
Only when genuinely blocked; otherwise omit this section.

Raw request:
$ARGUMENTS
