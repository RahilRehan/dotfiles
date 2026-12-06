---
name: rabbit-holes
description: Keep work generic and stop it sliding into rabbit holes, meaning special-case code, custom checks, over-engineering, or chasing one odd input. Guard mode runs during any change. Audit mode finds existing rabbit holes and proposes cuts. Use for "don't get into a rabbit hole", "keep it generic", "don't over-engineer", "where are we going into a rabbit hole", "are we getting into edge cases", or a review of complex logic.
---

# Rabbit holes

Keep changes generic and the pipeline simple. A clear workflow handles its own cases. A rabbit hole is code or effort spent on one rare case, input or platform when a generic change would do.

Never a rabbit hole: data loss, privacy, security, wrong numbers, or a broken main journey. Fix those.

## Guard mode (while working)

Stop when a fix is turning special: it only works for one input or site, it adds a new mechanism, it adds custom checks the LLM step could handle, or it's your third try at the same odd failure.

Then make the generic change instead, or skip the case and list it under "Not handled, on purpose". Rahil decides on skipped cases; never drop one silently.

## Audit mode (when asked)

Read-only. Find special-case logic, custom checks that repeat the LLM's work, and abstractions that have one caller. Have two or three reviewers on different models ask "generic design or rabbit hole?". Verify each finding in the code. Make cuts only after Rahil approves, and keep every feature.

Reply with a one-line verdict, then a table ranked by lines saved: where, what it handles, cut, keep or simplify, and lines saved.
