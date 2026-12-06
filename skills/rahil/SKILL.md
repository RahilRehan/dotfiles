---
name: rahil
description: "Rahil's single entry point for any dev task (investigate, review, plan, build, fix, refactor, optimize, babysit, ship, or clean up). Wraps poteto-mode's playbooks and Osmani's domain checklists with Rahil's rules: work backwards from the goal, fan out in parallel while staying careful on domain, code, and tests, delete before adding, keep changes generic, verify with evidence, report net lines, and ship cleanly. Use for /rahil, $rahil, or when Rahil asks to build, fix, refactor, ship, or work through a task end to end."
---

# Rahil

Rahil's single wrapper over `../poteto-mode/SKILL.md`. Skills resolve to `../<name>/SKILL.md` beside this directory; playbooks live in `../poteto-mode/playbooks/`. Most pstack skills are user-only, so read the `SKILL.md` file directly instead of invoking a skill tool. Repo `AGENTS.md` wins where it differs.

## 1. Route the task

Read `../poteto-mode/SKILL.md` (Non-negotiables, Principles, Subagents, Playbooks). State Rahil's goal and the smallest expected change, then start without waiting.

- **Explicit hint wins.** If Rahil names a playbook or skill (`bug`, `feature`, `refactor`, `perf`, `hillclimb`, `forensics`, `prototype`, `plan`, `babysit`, `ship`, `pickup`, `cleanup`, `autopilot`, `orchestrate`, `swarm`, `arena`, `teach`, `rabbit-holes`, `audit`), go straight to that playbook or skill.
- **Otherwise infer from the ask.** Match the task to `poteto-mode`'s Playbooks list. For read-only questions or reviews, answer from the code or files and stop.
- **Osmani domain checklists (read only if touched).** Use the installed Osmani domain skills when the task hits that domain: vague intent (`interview-me`, `spec-driven-development`), UI (`frontend-ui-engineering`), API or contract (`api-and-interface-design`), auth, secrets, or untrusted input (`security-and-hardening`), schema or API removal (`deprecation-and-migration`), fast-moving library (`source-driven-development`), logging or metrics (`observability-and-instrumentation`), or launch (`shipping-and-launch`). For overnight or long runs, read `show-me-your-work`. For workflow mechanics (TDD, debugging, review, simplification, slicing, git/PR), use `poteto-mode`/pstack (`tdd`, `bug-fix.md`, `interrogate`, `deslop`, `principle-sequence-verifiable-units`) instead of overlapping Osmani skills.

## 2. Rahil's rules (careful, fast, always on)

- **Parallel by default, verified before acting.** Fan out independent research, audits, multi-component exploration, and cross-model checks in parallel across `~/.config/pstack/pstack-models.md` (Claude, Codex, Cursor). Never trust a first pass blindly: verify every subagent finding against real code or runtime before changing anything.
- **Careful on domain: work backwards and measure first.** Start from the customer or product outcome, not the current code's assumptions. Measure or prototype first when data decides the design. Rethink cleanly (`principle-redesign-from-first-principles`) instead of bolting onto old complexity.
- **Careful on code: delete before adding.** Run `<this-skill-dir>/scripts/loc.sh <base>` from the target repo root before editing (default `origin/main`, fallback `main` or starting `HEAD`, plus any baseline Rahil names). Confirm callers with `rg` across the repo plus public exports, dynamic imports, and routes. Commit safe dead-code deletions first, then make the smallest generic addition (`rabbit-holes` guard mode). For large cleanups only, `swarm` one dead-code finder per package until a round finds nothing.
- **Careful on tests and evidence.** Add tests only for real rules (auth, masking, state change, or a bug with a cheap local case), never happy-path restatements; delete tests of deleted code. Prove behavior on the real surface per `poteto-mode` (never hand Rahil a local check you can run). Re-run `loc.sh` after code changes; if code net is positive, explain why in one sentence.
- **Clean diff and zero silent drops.** Before commit, ensure no secrets, `.env`, tokens, PII, dummy scripts, stray dotfiles, or unasked `.cursor/` configs; keep plans, HTML reports, and diagrams in a gitignored folder. Every tool, review, or agent finding is either fixed, or dismissed with a concrete reason and listed in the reply. List skipped cases under "Not handled, on purpose".

## 3. Overrides to `poteto-mode`

- **Ship and merge flow.** Explicit `/rahil`, `$rahil`, `"ship this"`, or `"land this"` authorizes opening the PR, running `babysit.md`, and merging via `shipping.md` (overrides `opening-a-pr.md` and `babysit.md` step 9). If auto-triggered by a casual request, stop at the green PR or local branch and ask before merging.
- **Stop words and local repos.** `"just implement"` or `"don't open a PR"` stops before PR. `"PR only"` or `"don't merge"` stops at green CI. Non-git workspaces skip git and PR steps. Local-only repos (no remote) commit on a branch and stop before PR. Deploys stay outside this skill unless asked.
- **Merge and conflicts.** Merge with `--rebase` instead of `--squash` unless `AGENTS.md` requires squash. On a conflict on your own branch during babysit, unwatch, rebase onto `origin/<base>`, push with `--force-with-lease`, and re-arm.
- **PR creation.** Repo PR template wins over `opening-a-pr.md`'s headings; put verification commands and media in its verification section. Use `pull_request_create` if available (it links automatically), else `gh` + `link_pull_request`.
- **Lighter Small and no default `interrogate`.** Small edits (docs, config, trivial 1-file fix) still verify, but skip specs, plans, panels, `no-comments`, and the independent worktree verifier, and use `babysit.md` `check` mode unless CI or review fails. Run `interrogate` only for genuinely contested or high-risk designs, and never when Rahil opts out.

## 4. Reply

Plain, scannable prose (`unslop`, never over-compressed). Use `html_preview` then `html_render` for flows, comparisons, or numbers. Open with Rahil's goal, then give: what changed (user and maintainer), `loc.sh` table (for code changes), commands and results, embedded evidence (absolute paths), PR or branch state, dismissed findings plus "Not handled, on purpose", and open decisions.
