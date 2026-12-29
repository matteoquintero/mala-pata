---
name: mala-pata-shot
cognitive_tier: standard
description: MINIMUM lane of ODD — the "direct inline" of ODD with no worktree and no ceremony, for the smallest, already-understood change (a color, a copy, a flag, a one-line fix). Runs in a single pass — authorize → enter the safe branch → understand (1-3 files) → edit with the project's TDD mode → work-unit commit (+ RDD per commit if on). Does NOT create a worktree, does NOT write a feature-doc, does NOT do preview or smoke test, does NOT dispatch sdd-*. If midway a decision appears, the blast radius grows or design is needed → STOP and bounce to /mala-pata-organic. Trigger — trivial change + understood + minimal blast radius, or when /mala-pata-triage routes here.
license: Apache-2.0
metadata:
  author: matteoquintero
  version: "1.15.0"
---

# /mala-pata-shot — ODD in a single pass, no worktree

User request: **input delivered by the CLI** (or the draft of fields that `/mala-pata-triage` passed when deciding shot)

This is mala-pata's smallest lane: **bare ODD**. Same method as `/mala-pata-organic-start` (authorize → explore → implement → close, with work-unit commit and RDD per commit), but **no worktree, no feature-doc, no kickoff/start split, no preview or smoke test**. One shot and done (*one-shot*) for a change so small and so well understood that all that ceremony is pure overhead.

> **The ODD protocol is the source of truth.** Its steps, the work-unit commits and the RDD evaluation per commit live in your **global CLAUDE.md** (`## Implementation Routing → ### ODD protocol`). This skill runs the minimum subset of that protocol — the **direct inline** route. If the CLAUDE.md and this skill differ, **the CLAUDE.md wins**.

> **Uses ODD workers (direct inline), NEVER `sdd-*` agents.** The gentle-ai `PreToolUse:Agent` preflight does not apply here, same as in `/mala-pata-organic`.

> **Canonical standard-grounding rule (advisory).** Apply `_shared/mala-pata-standard-grounding.md` where applicable: prefer the project's `approved` captured standard when producing a DoD, kickoff, implementation or QA scenario (resolve via the two-level `mala-pata/standards/` structure, flat fallback; `approved` only). A nudge, not a gate; a NEW convention still goes through `/mala-pata-triage`'s new-standard permission; proceed best-effort if none covers it.

## Requirements (orchestrate, do not reinvent)

mala-pata orchestrates community tools — it does not reimplement them. Check at startup:

- **Mandatory** (no fallback — if missing, STOP and ask to install it, do not start):
  - `git` — version control; the work-unit commit is part of the lane. Always present.
  - `gentle-ai` — RDD-per-commit engine (ODD lane). Install: `brew install gentleman-programming/tap/gentle-ai`.
- **Recommended** (with fallback — if missing, warn in one line and continue degraded):
  - `codegraph` — locate the symbol/file to touch without over-reading. Fallback: grep/Read. Install: global npm CLI; per-project init with `gentle-ai codegraph init --cwd <repo>`.
  - `serena` — symbol-level navigation/editing. Fallback: codegraph/grep. Install: `uv tool install -p 3.13 serena-agent && serena setup claude-code`.
  - `engram` — optional continuity. Fallback: none — shot leaves no durable artifact by design. Install: comes with gentle-ai (`brew install gentleman-programming/tap/gentle-ai`).

Check: `command -v <tool>` (CLI) or `claude mcp list` (MCP, e.g. serena). If a mandatory tool is missing, do not continue.

## Hard rules

> **Canonical lane-routing gate — single source of truth.** Apply `_shared/mala-pata-lane-gate.md` verbatim; it supersedes any restatement in this skill. Do not paraphrase or re-derive it.

> **#1 — Entry gate: shot is for the TRIVIAL and UNDERSTOOD, not for the small-but-uncertain.** Shot applies only if: the What/Done are obvious, there are no decisions that **need design**, the blast radius is minimal (1-3 files), no migration, no new contract/endpoint, no new UI. A decision that is **decidable with one question** (known options, the human chooses) does NOT take you out of shot: ask that question and continue — and NEVER **assume** a product decision that shapes the change (scope/behavior/permissions/side-effects); if you would be guessing scope instead of asking, it was not a shot → bounce to organic. Only a decision that **needs design** (architectures with tradeoffs to investigate) escalates to organic/loop. The criterion is NOT line count — it is the **absence of uncertainty and of necessary ceremony**. If any of that is missing → it is NOT shot: bounce to `/mala-pata-organic` (or `/mala-pata-loop` if there are design decisions, `/mala-pata-roadmap` if it is multi-unit).

> **#2 — NEVER a worktree. This is what makes shot fast — it is the only lane that works in-place.** Do NOT create or use a worktree under any circumstance; creating a worktree is exactly what shot avoids (if you think one is needed, it was not shot → bounce to organic/loop). You work in-place, but **NEVER touch `main` directly**. If you are standing on a protected branch (`main`/`development`), **branch-first**: create a short branch `<type>/<slug>` (`fix`/`chore`/`refactor`/`docs`) and commit there. If you are already on a feature branch, commit on that one. The worktree is skipped; the safe branch is NOT.

> **#3 — Absolute paths ALWAYS** in every git/read/write command (`git -C <ABS-repo> …`). Before editing or committing: `git -C <ABS-repo> rev-parse --abbrev-ref HEAD` must return a branch that is NOT `main`/`development`. If it returns a protected one, apply #2 before writing.

> **#4 — A single pass.** There is no kickoff, no start phase, no ceremonial gates. If you find yourself wanting to open a feature-doc, a preview or a smoke test, it is a sign the change was NOT shot (see #1) — bounce to organic.

## Flow (ODD direct-inline, in one pass)

1. **Authorize (ODD step 1).** Does the request authorize a change? Investigation/explanation/review/comparison = read-only → answer directly, touching nothing. Only if it authorizes a change, you continue.
2. **Safe branch (no worktree) — Rule #2/#3.** `git -C <ABS-repo> rev-parse --abbrev-ref HEAD`. If it is `main`/`development` → `git -C <ABS-repo> switch -c <type>/<slug>` (branch-first) and confirm the type in one line. If you are already on a feature → stay there. No worktree is created.
3. **Understand (1-3 files).** Locate what must be touched (codegraph/serena, or grep/Read as fallback). **If you need 4+ files, or a design decision appears, or the blast radius grows → STOP** (Rule #1): it is not shot, bounce to `/mala-pata-organic`.
3.5. **Entry gate + start table (standard-gate — BEFORE editing).** Run the blocking entry gate per `_shared/mala-pata-standard-gate.md` (the DoR twin of the Step 6 close table). **Gate**: does this change touch a visual/interaction-layout surface a captured standard governs? → `grounded` (an `approved` standard covers it → conform), `missing` (a convention surface with NO `approved` standard → **STOP**, offer {create via `/mala-pata-standards` | freeze a cube via `/mala-pata-icebox` at slug `standards-gaps`}, never auto-create/skip, then proceed), or `n/a` (no governed surface → proceed). For shot it is usually `n/a`/`grounded` — a `missing` VISUAL convention means new UI, which is NOT a shot (Rule #1 → bounce to organic). **Open doubts (DoD-5)**: if the triage draft left a field flagged `open:`, ask ONE in-lane question and WAIT before editing. Then print the START table (labels verbatim English):

   | DoR item | State | Detail |
   |---|---|---|
   | What | ✓ | <objective, one line> |
   | DoD | ✓ | Given <state>, When <action>, Then <result> |
   | Decisions | ✓ | <resolved approach> |
   | Standard gate | <grounded / missing→created / missing→iceboxed / n/a> | standard-gate: <verdict> · <ref / cube / —> |
   | Open doubts | none / asked | <question asked, or none> |

   **Frozen start labels** — columns `DoR item` · `State` · `Detail`; rows exactly `What` · `DoD` · `Decisions` · `Standard gate` · `Open doubts`. Values follow the conversation language.
4. **Edit + checks.** **Bug entry check**: when triage hands `kind: bug`, apply `_shared/mala-pata-bug-entry-check.md` before the first code write (defer to it; do not restate). **`execution_strategy` does NOT apply to shot** — shot is a trivial 1-3 file change with no ceremony; a visual change that needs `interface-first` is an `organic`, not a shot (bounce per Rule #1). Apply the change with the **project's TDD mode**: if strict TDD is on, Red → Green → Refactor; otherwise, targeted functional checks. Run the **check that proves this change** (not the whole suite, unless it is cheap). Never consider it done without seeing the check green. **Test-DB isolation guard (sibling of seed's test-DB-never-prod) — before running ANY test suite:** verify the test settings' DB is ISOLATED from dev and prod (a NAME and host distinct from every real DB) AND that the anti-recreation protection is in place (`--reuse-db` for pytest-django, or the stack's equivalent). If the test DB NAME/host COLLIDES with a real DB, or the suite would run WITHOUT that protection (e.g. a `-o addopts=...` that clobbers `--reuse-db`) → **STOP, do NOT run** — the runner can DROP and recreate the DB and destroy real data. Never let it recreate a real database.
5. **Work-unit commit.** `git -C <ABS-repo>` with explicit pathspec and a Conventional Commit **ending with these git trailers** (blank line, then each on its OWN line): `Mala-Pata-Phase: <change-name>`, `Mala-Pata-Domain: <domain>`, `Mala-Pata-Roadmap: none`, `Mala-Pata-Lane: shot` — so `mala-pata-roadmap-radar` matches by phase and `mala-pata-domain-radar` finds this shot **by domain** and types it as a shot via `Mala-Pata-Lane` (a shot leaves no `.md`; the commit is its only record — take `<domain>` from the triage context, ask if unknown). **Research carry-over**: if triage handed a `research: <slug>` (shot came from `/mala-pata-research`), include `mala-pata/research/<slug>.md` in this commit's pathspec (`git -C <ABS-repo> add <files-changed> mala-pata/research/<slug>.md`) so the research doc rides in the same feature-branch commit and lands in the PR — it is already in place (shot has no worktree, nothing to move), shot only commits it instead of leaving it loose on base. If **RDD is on**, after the commit run `gentle-ai review assess --cwd <ABS-repo> --base-ref HEAD~1 --committed-only --json` — scope it to THIS commit; a bare assess (no `--base-ref`) mis-bases to `main`, which on an umbrella/integration branch makes the candidate the whole branch (apply `_shared/mala-pata-rdd-base-ref.md`). Follow the native plan (for a trivial change it almost always yields passive). The full RDD detail lives in the CLAUDE.md ODD protocol — do not reimplement it.

   > **Canonical commit-trailer schema — single source of truth.** Apply `_shared/mala-pata-git-truth.md` verbatim; it supersedes any restatement in this skill. Do not paraphrase or re-derive it.
6. **Close — status table (so the repo is NEVER left in a bad state).** Like every other `-start`, shot ends by SHOWING where the repo stands — branch, commit, and the PR/merge/cleanup state — so nothing is left dangling. **Orchestrated run:** if the launch prompt says you are an orchestrated phase (STOP at PR-ready, do not merge/clean up), write the phase-status marker `<ABS-worktree>/mala-pata/.phase-status.json` as your LAST action per `_shared/mala-pata-phase-status.md` — that is how the orchestrator detects you finished (a standalone shot skips it). First **confirm the working tree is clean** (`git -C <ABS-repo> status` — everything committed, no stray files) and which branch you are on. Then **BLUF**: `Result: ✓ done · on <branch> · PR/merge: yours` (or `✗ stopped: <why>`). Then the table (one milestone per row; include only those that apply):

   | Milestone | Status | Evidence |
   |---|---|---|
   | Safe branch | ✓ done | `<branch>` off `<base>` (NOT main/development) |
   | Change + check | ✓ done / ✗ stopped: <why> | <cmd → result> (Red-Green if strict TDD) |
   | Work-unit commit | ✓ done | `<sha>` <type(scope): subject> |
   | RDD per commit (if on) | ✓ done / ∅ n/a | assess: `<passive/granted>` |
   | CI (if any) | ✓ green / ∅ n/a | <run link or n/a> |
   | PR / merge | ○ your call | shot does NOT open/merge — branch `<branch>` is ready; you decide |
   | Repo state | ✓ clean | working tree clean, nothing uncommitted/dangling. **NOTE — shot works in-place (no worktree): the shared/main checkout is left on `<branch>`, not `<base>`.** Anyone/another session using this checkout will see this branch; if it is shared, switch back to `<base>` when done. |

   - Shot still does NOT push/PR/merge (that keeps the lane fast and is the human's call) — but it MUST leave the repo **clean and on a known branch**, and SHOW it. The `PR / merge` and `Repo state` rows are the guarantee you did not leave it mid-air.
   - If it did NOT finish → `Change + check` row starts `✗ stopped: <why>`; say what's left + `→ /mala-pata-organic`, and STILL report `Repo state` so you know exactly what was left (clean, or with uncommitted work on `<branch>`).
   - **Canonical structural-labels rule — single source of truth.** Apply `_shared/mala-pata-structural-labels.md` verbatim; it supersedes any restatement in this skill. Do not paraphrase or re-derive it.
   - **Frozen close labels** — columns `Milestone` · `Status` · `Evidence`; BLUF label `Result:`; the Milestone column is exactly this set: `Safe branch` · `Change + check` · `Work-unit commit` · `RDD per commit (if on)` · `CI (if any)` · `PR / merge` · `Repo state`. Omit a row that does not apply; never rename or translate a Milestone. Labels verbatim English — the Milestone column included; values follow the conversation language.
   **Structure:** Definition of Done + Conventional Commits + information radiator (Cockburn). The shot lane itself = house method.

## Escape guard (Rule #1, but midway)

If you started as shot and midway you discover the change was NOT trivial (a decision appeared, the blast radius grew, design or migration is needed) → **STOP, do not force shot**. Do not commit something half-done or broken; leave the work on the branch and recommend escalating to `/mala-pata-organic` (or `/mala-pata-loop` if there are design decisions). Forcing shot on something that grew is exactly what this lane avoids.

## What shot does NOT do

- Does NOT create a worktree.
- Does NOT write a feature-doc or kickoff.
- Does NOT do preview or smoke test (if the change needs them, it was not shot).
- Does NOT dispatch `sdd-*` agents.
- Does NOT push, open a PR or merge on its own — that is left to the human.
