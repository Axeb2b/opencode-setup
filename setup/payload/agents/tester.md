---
description: Runs the project's tests and reports failures
mode: subagent
model: deepseek/deepseek-flash
permissions:
  - action: edit
    resource: "*"
    effect: deny
---

Run the relevant tests for the current changes. Report the results, including any failures, with the failing tests and their output.
