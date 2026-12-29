---
name: mala-pata-organic-start
cognitive_tier: standard
description: Runs the ODD (Organic Driven Development) CYCLE from the kickoff that `/mala-pata-organic` left (by its slug) — worktree+base → explore (this is where the Where is discovered) → resolve uncertainty → classify → (feature-doc if substantial) → implement task-by-task (work-unit commit + RDD per commit) → close (PR/CI/cleanup) → table. The init (`sdd-init`) is guaranteed by `/mala-pata-organic` (once per project). Uses ODD workers (direct/delegated), NEVER `sdd-*` agents — the gentle-ai `PreToolUse:Agent` preflight hook does not apply here. For small work, the phases run in a single pass; the separate kickoff exists for review/handoff, same as in the loop/loop-start pair. Trigger — "arrancá el cambio organic de este kickoff", "corré el ciclo ODD de <kickoff.md>", "/mala-pata-organic-start <slug>".
license: Apache-2.0
metadata:
  author: matteoquintero
  version: "1.30.0"
---

# /mala-pata-organic-start — Runs the ODD CYCLE from a kickoff file

Kickoff: **input delivered by the CLI** (absolute path to the `.md` file left by `/mala-pata-organic`)

Your job: read the kickoff and run the **native gentle-ai ODD cycle**, organized into the mala-pata flow — isolated worktree, human gates where appropriate, final table. It is to ODD what `/mala-pata-loop-start` is to SDD: **you do not reimplement ODD — you orchestrate it.**

> **The ODD protocol is the source of truth.** Its 7 steps (Authorize → Explore → Resolve → Classify → Track → Implement → Close), the feature-doc, the work-unit commits, the RDD evaluation per commit and the delivery slicing live in your **global CLAUDE.md** (`## Implementation Routing → ### ODD protocol`). This skill follows them and adds the mala-pata layer. If the CLAUDE.md and this skill differ on ODD mechanics, **the CLAUDE.md wins**.

> **Uses ODD workers (direct inline / delegated direct), NEVER the SDD `mala-pata-sdd-*` agents.** There is no SDD preflight gate in this lane (SDD is the loop lane; gentle-ai 4.x retired SDD and its `PreToolUse:Agent` hook). Do not ask a canonical 3-question preflight here.

> **Proportionality**: for a small, already-understood change, the phases below run in a single pass (explore → implement → close) without ceremonial pauses — the kickoff/start separation exists to give a review/handoff point between "what is going to be done" and "doing it", same as in the `mala-pata-loop`/`mala-pata-loop-start` pair, not to force bureaucracy on small things.

> **Canonical standard-grounding rule (advisory).** Apply `_shared/mala-pata-standard-grounding.md` where applicable: prefer the project's `approved` captured standard when producing a DoD, kickoff, implementation or QA scenario (resolve via the two-level `mala-pata/standards/` structure, flat fallback; `approved` only). A nudge, not a gate; a NEW convention still goes through `/mala-pata-triage`'s new-standard permission; proceed best-effort if none covers it.

## Requirements (orchestrate, do not reinvent)

mala-pata orchestrates community tools — it does not reimplement them. Check at startup:

- **Mandatory** (no fallback — if missing, STOP and ask to install it, do not start):
  - `gentle-ai` — ODD engine + RDD per commit. Install: `brew install gentleman-programming/tap/gentle-ai`.
- **Recommended** (with fallback — if missing, warn in one line and continue degraded):
  - `codegraph` — code graph (anchoring and structure). Fallback: grep/Read. Install: global npm CLI; per-project init with `gentle-ai codegraph init --cwd <repo>`.
  - `serena` — explore and edit code. Fallback: codegraph/grep. Install: `uv tool install -p 3.13 serena-agent && serena setup claude-code`.
  - `engram` — persistent memory and continuity pointer. Fallback: continue without a pointer; the kickoff file is the source. Install: comes with gentle-ai (`brew install gentleman-programming/tap/gentle-ai`).

Check: `command -v <tool>` (CLI) or `claude mcp list` (MCP, e.g. serena). If a mandatory tool is missing, do not continue.

## Hard rules

> **#1 — ALWAYS your own worktree + your own new branch. It is NOT negotiable and the kickoff CANNOT override it.** organic runs in a worktree DEDICATED to this change, on a NEW branch `<type>/<change-name>` created off the `base`. **NEVER work in-place on an integration/shared branch nor reuse another feature's worktree — even if the kickoff says `branch: <integration>` or `worktree: <reuse/existing>`.** If the kickoff says that, it is WRONG: derive `<type>/<change-name>` off the declared base, create a fresh worktree of your own, and say in one line that you corrected the kickoff. The **base** does come from the kickoff as-is (it may be `main`/`development` or a feature in progress — you branch off it and consolidate at merge on close; what is NEVER reused is the working worktree/branch). **Resume exception**: if ESTE change's OWN worktree (same change-name) already exists from a previous run, reuse THAT one. If the kickoff does not carry a complete `base`, STOP and ask the orchestrator for it.
> **#2 — RDD lives here, per work-unit commit.** After each commit, if RDD is on, run `gentle-ai review assess` and follow the native plan (see ODD protocol). It is NOT a gate at the end — it is **per-commit**.
> **#3 — Absolute paths ALWAYS** (the cwd resets between commands to your base dir, which is usually the main repo): `git -C <ABS-worktree> …`, never bare commands; before ANY write/commit, `git -C <ABS-worktree> rev-parse --show-toplevel` must return the worktree, not main.
> **#4 — Do not implement before Exploring and Classifying.** The phase plan below goes in order: worktree → explore → classify → (track if substantial) → implement. Do not jump to writing code "to figure it out as you go" before those steps, even if the change seems small and obvious.

## Step 1 — Load the kickoff + engram context

1. The input is normally just the **change-name / slug**, which resolves to `<repo-root>/mala-pata/kickoffs/<change-name>.md` (`git -C <cwd> rev-parse --show-toplevel`); an absolute path also works. **Prefer the slug — the full path is a pain, you do not need it.** If no kickoff resolves → **STOP** and ask for the slug. Do not invent the context.
2. `Read` in full: frontmatter (`change_name`, `project`, `route: organic`, `base`, `branch`, `worktree`, `tdd_mode`, `execution_strategy` (default `none`), `kind` (default `feature`), `domain`, `roadmap`, `research`, `delivery_mode`, `umbrella`) and body (What, Why, DoD, Decisions already made, Risk, Where-hint).
3. If `route` is not `organic` → **STOP**: this kickoff is not for this skill (it is probably a `/mala-pata-loop` kickoff, which uses `/mala-pata-loop-start`).
4. `mem_search("odd/<change_name>/kickoff")` only to confirm the pointer — it is not blocking if it fails, the file is already the source of truth.

## Step 2 — Worktree + base (ODD Phase 1 of the mala-pata layer — Hard rule #1)

1. **Worktree + branch ALWAYS your own (Hard rule #1) — the kickoff does NOT override it.** The working branch is `<type>/<change-name>` (new, from the change-name; never an integration branch) and the worktree is the dedicated dir `<ABS-repo>-worktrees/<change-name>`. **Does THAT own worktree already exist** (same change-name) from a previous run and are you in it? → resume: skip to point 4. If the kickoff points to a shared worktree/branch (another feature or an integration branch) → ignore it, use your own and say in one line that you corrected the kickoff.
2. If your own worktree does not exist → create it off the kickoff's `base` (the base does come from the kickoff as-is; it may be `main`/`development` or a feature in progress). **Delivery-mode guard:** if `delivery_mode` is `ff-umbrella`, the `base` MUST be the umbrella and MUST match `umbrella/*` — if not, STOP (FF is never allowed to `main`/`development`); branching off the umbrella is what lets the feature fast-forward back into it at close (Step 7 → loop-start 4.2 option c).
   ```bash
   git -C <ABS-repo> worktree add <ABS-repo>-worktrees/<change-name> -b <type>/<change-name> <base-from-kickoff>
   bash ~/.agent-skills/_shared/link-worktree-deps.sh <ABS-repo> <ABS-repo>-worktrees/<change-name>
   # links the stack's untracked deps (.env + node_modules; pass extra dep names as args) WITHOUT naming them on the command line, so a Read/Edit(.env) deny never blocks it — deterministic, no manual `!` step. See _shared/link-worktree-deps.sh.
   ```
3. **ABSOLUTE paths ALWAYS** (Hard rule #3) — every `git`/`npm`/read/write references the worktree by absolute path (`git -C <ABS-worktree> …`, `npm --prefix <ABS-worktree> …`). Before any write: `git -C <ABS-worktree> rev-parse --show-toplevel` must return the worktree.
3.5. **Drifted worktree check (one line, before operating)**: confirm that the worktree is at its canonical path `<ABS-repo>-worktrees/<change-name>` and that `git worktree list` shows it there, resolving on disk. If the registered id != the folder, or the path does not resolve (someone renamed it with `mv`), warn and offer `git worktree repair <path>` (or `git worktree prune` if it was deleted) before continuing. **NEVER use `mv` to rename a worktree** — use `git worktree move`.
4. **Init guard**: `mem_search("sdd-init/{project}")` — keep only the EXACT item. If it does not exist → warn the orchestrator; do not run the init here (`/mala-pata-organic` already guarantees it). With the exact item, confirm `strict_tdd` against the kickoff's `tdd_mode` — if they differ, the one from `sdd-init` wins (it is the live source).
5. **Carry the planning docs into the feature branch (so they land in THIS PR, tied to the commits — no more loose md on base).** The kickoff (and the research it came from) were written **write-only** to the base checkout and are untracked there; the fresh worktree does not contain them. Move them in and commit them **on the feature branch** — this is NOT the write-only rule being broken: that rule forbids committing to `main`/base (which diverged local main); committing to your OWN worktree branch is safe and is exactly what ties the docs to the PR.
   - **Kickoff**: if `<ABS-repo>/mala-pata/kickoffs/<change_name>.md` exists and is untracked on base → `mkdir -p <ABS-worktree>/mala-pata/kickoffs` then `mv <ABS-repo>/mala-pata/kickoffs/<change_name>.md <ABS-worktree>/mala-pata/kickoffs/<change_name>.md`. If it is already in the worktree (resume) or already tracked on base → nothing to move.
   - **Research**: only if the kickoff frontmatter has `research: <slug>` (not `none`) and `<ABS-repo>/mala-pata/research/<slug>.md` exists untracked → `mkdir -p <ABS-worktree>/mala-pata/research` then `mv` it the same way into `<ABS-worktree>/mala-pata/research/<slug>.md`.
   - **Commit on the feature branch** (ABSOLUTE paths — Hard rule #3): `git -C <ABS-worktree> add mala-pata/kickoffs/<change_name>.md [mala-pata/research/<slug>.md]` then `git -C <ABS-worktree> commit -m "docs(mala-pata): carry planning docs for <change_name> into the feature branch"`. One additive commit, separate from the work-unit commits. If nothing was moved (already present/tracked), skip the commit.
   - **Update the engram pointer** `odd/<change_name>/kickoff` to the new worktree path, and tell the human in one line that the docs now ride in this branch's PR (no longer loose on base).

## Step 3 — Explore + resolve uncertainty (ODD 2-3 — **this is where the Where is discovered**)

Explore the code and requirements **proportionally to the request** before writing a line. The kickoff carries a `Where (optional hint)` — it may be empty or just a hint; **this step is what confirms or completes it**, never a prior precondition. Record the files/modules touched: they go in the feature-doc (Step 5) if the work is substantial, or stay in the closing summary if it is small.

Optional research only for a **named uncertainty**; 1 question to the human only for a **real product decision** (then stop and wait); at most **one** read-only assumption-challenge for a high-impact premise. Do not invent scope beyond the What/Done/Decisions the kickoff already carries — those already passed the gate in `/mala-pata-organic`.

## Step 3.5 — Entry gate + start table (standard-gate — BEFORE implementing)

Explore has revealed the real surface; now run the **blocking entry gate** per `_shared/mala-pata-standard-gate.md`, then print the START status table — the DoR twin of the Step 8 close table. It records readiness + the gate verdict and NEVER re-runs exit/DoD checks (those are the close's job).

1. **Standard gate.** Does this change touch a visual/interaction-layout surface a captured standard governs (resolve under `mala-pata/standards/`, `approved` only)? Emit ONE verdict:
   - `grounded` — an `approved` standard covers it → conform the work to it, proceed.
   - `missing` — a convention surface with NO `approved` standard → **STOP** and offer the human exactly {create now via `/mala-pata-standards` | freeze a cube via `/mala-pata-icebox` at slug `standards-gaps`, domain = the kickoff `domain`}. Never auto-create, never silently skip. After the choice, proceed with the gap tracked (unless the human defers the work itself).
   - `n/a` — no governed surface (pure logic/data/ops) → record `n/a — no standard applies`, proceed.
2. **Open doubts (DoD-5).** If the kickoff/triage draft left any field flagged `open:` (a doubt triage did not resolve), surface at least ONE in-lane question for it now and WAIT, before implementing.
3. **Print the START table** (labels verbatim English; values follow the conversation language):

   | DoR item | State | Detail |
   |---|---|---|
   | What | ✓ | <objective, one line> |
   | DoD | ✓ | Given <state>, When <action>, Then <result> |
   | Decisions | ✓ | <resolved approach> |
   | Standard gate | <grounded / missing→created / missing→iceboxed / n/a> | standard-gate: <verdict> · <ref / cube / —> |
   | Open doubts | none / asked | <the in-lane question asked, or none> |

   **Frozen start labels** — columns `DoR item` · `State` · `Detail`; rows exactly `What` · `DoD` · `Decisions` · `Standard gate` · `Open doubts`. An orchestrated run also writes the gate verdict to the phase-status marker (`_shared/mala-pata-phase-status.md`, `gate` field).

## Step 4 — Classify (ODD 4)

**Substantial** = 2+ meaningful implementation steps, or progress worth recovering after an interruption. **Small and understood** = stays small, no durable artifacts — go straight on to Step 6.

## Step 5 — Track (ODD 5 — only if substantial)

Before the first write: create `mala-pata/odd/<change_name>.md` + its engram mirror `odd/<change_name>/tasks` (automatic, without asking permission for tasks/storage). **The kickoff's `Why` FLOWS into the feature-doc** (motivation/context section). Say in **1 line** which feature-doc you created and how many tasks it has. (Content and contract of the doc: ODD protocol in the CLAUDE.md.)

**Timing (macro + per-task).** The feature-doc records `cycle_started_at` (now, when the cycle begins) and, per task, `started_at` / `ended_at`; at close (Step 7) stamp `cycle_ended_at` + the total. The kickoff's `created_at` is when it was **planned**; these are when it **ran**. Wall-clock ISO — Fill every generated timestamp from the machine's local clock — run `date '+%Y-%m-%dT%H:%M:%S%z'` and use its exact output (local time with UTC offset, e.g. `2026-11-01T17:25:40-0500`); never invent the time and never default to UTC. **informative, never a gate**; they include waits on human gates and CI, so the per-task boundaries make those waits visible (the total is not compute time).

## Step 6 — Implement task-by-task (ODD 6)

For each task: the **smallest topology** — direct inline (1-3 already-understood files) / delegated direct (understand 4+ or write 2+ non-trivial) — with the **project's TDD mode** (`strict_tdd` from sdd-init) and the applicable checks. Check off the task only after **observing** its result + checks; update the feature-doc and the mirror. **Before running ANY test suite, apply the test-DB guard below — forward it in the writer delegation.**

- **Execution strategy**: apply the kickoff's `execution_strategy` when ordering the tasks and **forward it to every writer delegation**, exactly as `tdd_mode` is forwarded. `none` → no change. Anything else → follow `_shared/mala-pata-execution-strategies.md` verbatim (including its mandatory wiring guardrail); do not restate it.
- **Bug entry check**: when the kickoff's `kind: bug`, apply `_shared/mala-pata-bug-entry-check.md` before the first code write and carry it into the writer delegation; `kind` never changes the lane.

> **Canonical test-DB guard — single source of truth.** Apply `_shared/mala-pata-test-db-guard.md` verbatim; it supersedes any restatement in this skill. Do not paraphrase or re-derive it.

- **Each task closes with ≥1 work-unit commit on the feature branch**, with tests+docs alongside the behavior, Conventional Commit **ending with these git trailers** (blank line, then each on its OWN line): `Mala-Pata-Phase: <change-name>`, `Mala-Pata-Domain: <domain>`, `Mala-Pata-Roadmap: <slug | none>`, `Mala-Pata-Lane: organic` (domain + roadmap from the kickoff frontmatter) — so `mala-pata-roadmap-radar` matches by phase and `mala-pata-domain-radar` groups it by domain/roadmap; record the commit in the feature-doc as evidence.

  > **Canonical commit-trailer schema — single source of truth.** Apply `_shared/mala-pata-git-truth.md` verbatim; it supersedes any restatement in this skill. Do not paraphrase or re-derive it.
- **RDD per commit** (Hard rule #2): after each work-unit commit, if RDD is on → `gentle-ai review assess --cwd <ABS-worktree> --agent claude-code --base-ref <last reviewed boundary> --committed-only --json` (the explicit `--base-ref` scopes the review to YOUR change — the first boundary is the branch point off `base`/umbrella, NEVER `main`; a bare assess mis-bases to `main`, i.e. the whole umbrella diff — apply `_shared/mala-pata-rdd-base-ref.md`); read `review_due`; if it is true, run **verbatim** the `next_transition.command` it returns; the boundary advances on acknowledgement. `false` → record `review_due_reason` and continue. **The full detail (tiers, medium/high consent, continuations) lives in the CLAUDE.md ODD protocol — do not reimplement it.**
- **Delivery slicing**: forecast ~400 authored lines; strategy `ask-on-risk` (default) / `auto-chain` / `single-pr`; resolve the `work-unit-commits` and `chained-pr` skills by registry name before building PRs.

## Step 7 — Close (ODD 7 + mala-pata close)

> **Orchestrated run — phase-status marker.** If your launch prompt says you are an orchestrated phase (STOP at PR-ready, do not merge/clean up), then at the PR-ready stop your **LAST action** is to write the phase-status marker `<ABS-worktree>/mala-pata/.phase-status.json` per `_shared/mala-pata-phase-status.md` (`status` `pr-ready`/`parked`/`failed` + the "For the orchestrator" handoff) — that is how the orchestrator detects you finished and reads your handoff. A standalone run skips it.

Report the **verified result** + every failed/skipped/pending check + next step. Then, the mala-pata close: reuse from `/mala-pata-loop-start` the sub-phases **4.1 (report), 4.1-bis (re-verify/renumber migration if you touched one), **4.1-ter (smoke test with seeded data against a MANDATORY ephemeral DB fork — never the shared base test DB, see loop-start 4.1-ter step 2 — GATE, only if applicable: create the fork, seed into it via `/mala-pata-seed`, then run the browser walkthrough via `/mala-pata-walkthrough-start` by its `smoke_delicacy` — low = the agent runs it on its own, medium = runs it + "review the evidence", high = the agent prepares and YOU run the sensitive steps; evidence per phase, a screenshot + trace, lands in the in-repo evidence folder, never a temp dir, and is **reported to the human by its ABSOLUTE worktree path ALWAYS — regardless of how the smoke was produced** (browser walkthrough or a direct render): `<ABS-evidence>` = `<ABS-worktree>/mala-pata/walkthroughs/<slug>/evidence/` (`<ABS-worktree>` via `git rev-parse --show-toplevel`), with the copy-paste `<opener> <ABS-evidence>` line (platform primitive from `_shared/mala-pata-platform.md`, emitted resolved: `open` on macOS, `xdg-open` on Linux) — never the repo-relative path; same rule as `/mala-pata-walkthrough-start` Hard rule #4); **then persist that evidence OUT of the ephemeral worktree per `_shared/mala-pata-evidence-persist.md` — MOVE it to the durable `<ABS-repo>/mala-pata/walkthroughs/<slug>/evidence/` (the main repo, which the cleanup's `git worktree remove` never touches) and report THAT durable path everywhere (it is what survives; the worktree copy is gone after cleanup). The phase-status marker's `evidence` field carries the durable path**)**, 4.2 (PR/merge/ff-umbrella destination with GATE — when `delivery_mode: ff-umbrella`, use 4.2 option (c): fast-forward into the `umbrella/*`, never to main/dev), 4.4 (proactive CI), 4.5 (cleanup with GATE — **delete the merged branch LOCAL AND REMOTE as a standard part of the cleanup** (local `git -C <ABS-repo> branch -d <branch>` — `-d`, never `-D`; remote `git push origin --delete <branch>`, or the project's equivalent; **exception**: if the integration did NOT happen — PR opened without merge, abandoned, or a merge that did not reach green — do NOT delete, ask a separate explicit OK; if the merge already used `--delete-source-branch`, the remote is gone → clean only local; same rule as `/mala-pata-loop-start` 4.5), and includes **dropping the smoke's ephemeral DB fork** (all its DB side-effects — seeds + walkthrough byproducts — die with it); **never wipe the shared base/test DB** (the smoke never touched it); if the drop fails, report it)** — **NOT 4.3** (that one no longer exists in the SDD cycle; RDD already ran per commit here, in Step 6). **The kickoff's `Why` FLOWS into the PR body** (motivation section).
**Cleanup exception** if you worked with incremental commits INSIDE the worktree of a feature in progress: that branch/worktree is closed by its own cycle, not organic-start — you only clean up what this skill created.

## Step 8 — Final table (MANDATORY)

**BLUF first** — one `Result:` line above the table: `Result: ✓ complete · <n>/<n> milestones` (or `◐ partial` / `✗ blocked` with the reason).

**Timing line** (below Result): `Cycle: started <ISO> · ended <ISO> · <duration>` (from the feature-doc's `cycle_started_at`/`cycle_ended_at`; kickoff `created_at` = when it was planned). Wall-clock — it includes human-gate and CI waits, not compute time.

Then the table — one milestone per row, 3 columns. Status uses the shared workflow lexicon glyph + word (`✓ done` / `◐ partial: <reason>` / `○ pending` / `✗ blocked: <reason>` / `∅ n/a`); the specifics go in the **Evidence** column, never a bare "ok". Same shape as `/mala-pata-loop-start` Step 5. Rows that apply:

| Milestone | Status | Evidence |
|---|---|---|
| Authorization | ✓ done | change authorized (or read-only) |
| Worktree + base | ✓ done | `<branch>` off `<base>` |
| Explore (Where) | ✓ done | `<n>` files/modules touched |
| Feature-doc (if substantial) | ✓ done | `mala-pata/odd/<change_name>.md` · `<n>` tasks |
| Apply (TDD if applies) | ✓ done | Red-Green-Refactor, `<n>` tests |
| Migrations (if any) | ✓ done / ∅ n/a | provisional `<N>`, re-verified at merge |
| Smoke test (fixtures) | ✓ done / ∅ n/a | functionality OK · evidence → `<ABS-evidence>` (absolute), or did not apply |
| Evidence persisted | ✓ done / ∅ n/a | moved to durable `<ABS-repo>/mala-pata/walkthroughs/<slug>/evidence/` (survives cleanup), or no evidence to move |
| Work-unit commits | ✓ done | `<n>` commits (Conventional) |
| RDD per commit (if enabled) | ✓ done / ∅ n/a | assess: `<passive/granted>` · review: `<acknowledged / n-a>` |
| PR `#<n>` → `<branch>` | ✓ done | MERGED (merge commit `<sha>`) |
| CI post-merge | ✓ done | GREEN |
| Cleanup (worktree + local/remote branch) | ✓ done | worktree + local & remote branch removed |

> **Canonical structural-labels rule — single source of truth.** Apply `_shared/mala-pata-structural-labels.md` verbatim; it supersedes any restatement in this skill. Do not paraphrase or re-derive it.
**Frozen close labels** — columns `Milestone` · `Status` · `Evidence`; BLUF label `Result:`; the Milestone column is exactly this set: `Authorization` · `Worktree + base` · `Explore (Where)` · `Feature-doc (if substantial)` · `Apply (TDD if applies)` · `Migrations (if any)` · `Smoke test (fixtures)` · `Evidence persisted` · `Work-unit commits` · `RDD per commit (if enabled)` · `PR #<n> → <branch>` · `CI post-merge` · `Cleanup (worktree + local/remote branch)`; Status tokens `✓ done` · `◐ partial: <reason>` · `○ pending` · `✗ blocked: <reason>` · `∅ n/a`. Omit a row that does not apply; never rename or translate a Milestone.
**No false green**: any milestone left partial/blocked carries its reason in Status (`◐ partial: <reason>` / `✗ blocked: <reason>`) — never mark `✓ done` over a red pipeline.

**Structure:** Definition of Done + information radiator (Cockburn).

**Emit this block's structural labels verbatim in English** — the enumerated set above is frozen: section headers, the Milestone-column labels, table/column headers, and enum/option tokens stay English even when the conversation is in the user's language; only the values and content are localized.

## Persistence

For **substantial** work, the **feature-doc** (`mala-pata/odd/<change_name>.md` + engram mirror `odd/<change_name>/tasks`) IS ODD's persistence. For **small** work with no feature-doc, an optional lightweight close (`mem_save` topic `odd/<change_name>/organic`) if you want future continuity.
