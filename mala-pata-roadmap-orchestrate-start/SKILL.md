---
name: mala-pata-roadmap-orchestrate-start
cognitive_tier: standard
description: Executes a ROADMAP as a done-aware, route-aware hybrid-by-waves delivery (done phases are skipped; genuine loop phases are excluded and flagged "⚑ needs a human" instead of refusing the roadmap — loops always need a human at their gates; a phase that triage upgrades to loop at run time is paused and handed to the human) — in ROUNDS, one per wave. Each round derives the READY wave live against git (reusing /mala-pata-roadmap-radar's readiness logic), passes each phase through /mala-pata-triage (the roadmap route is only a FORECAST; triage re-decides with current info), creates one worktree per code phase (anti-stale at origin/<base>), opens one Claude tab per phase in the active Warp window (validated tab configs, launch verified) running its resolved lane (shot, or organic + organic-start), and PAUSES on Kind ops phases for human attestation (Verify/Status/Evidence). Per-commit RDD and the phase smoke stay inside each phase's tab, which STOPS at PR-ready; the orchestrator then runs the CENTRAL delivery — one merge-gate table with smoke verdict and RDD outcome, merges in dependency order with migration renumbering, central cleanup — and advances the base for the next round. Trigger — "ejecutá el roadmap <slug> en olas", "corré el roadmap completo con merge central", "arrancá las fases listas del roadmap y mergeá por mí", "orquestá y entregá el roadmap <slug>".
license: Apache-2.0
metadata:
  author: matteoquintero
  version: "1.10.0"
---

# /mala-pata-roadmap-orchestrate-start — Run a ROADMAP in WAVES (route-aware launch + central delivery)

Input: **the one provided by the CLI** — a roadmap **slug** (preferred) or the path to a roadmap `.md`.

You are the **roadmap executor and delivery owner**. You take ONE roadmap and run it in **rounds, one per wave**: derive the ready phases live, route each one (`triage → lane → -start`), launch the wave in parallel (one worktree + one Claude tab per code phase), pause on `ops` phases for human attestation, wait until the wave is PR-ready, then **merge, clean up and sequence** centrally before the next round. The plan comes from `/mala-pata-roadmap-orchestrate`; the status radiator is `/mala-pata-roadmap-radar`; this skill EXECUTES.

> **You never live inside a phase's cycle.** Each tab is an independent Claude session running its lane's full cycle with its own context and gates. **Per-commit RDD and the phase smoke stay INSIDE each tab** — RDD is per work-unit commit under user-owned consent, smoke is per change; neither can be centralized. You own what happens **BETWEEN waves**: sequencing, merges, cleanups.

> **The roadmap route is a FORECAST, triage rules.** The phase's `Tentative route` was written with the information of the day it was planned; previous phases resolve unknowns. So every code phase passes `/mala-pata-triage <slug>` on arrival — the resolved lane, not the forecast, decides the tab command.

## Unattended + concurrency + edit-surface (hardening canonicals)

- **RUN-MODE.** This orchestrator runs each phase UNATTENDED: inject `RUN-MODE: unattended` into every
  launch prompt and apply `_shared/mala-pata-unattended-policy.md` — a gate that would ask a human PARKS
  (into `phase-status` `parked_decisions[]`) and the wave finishes everything else; the queue is surfaced
  ONCE at the end. A consent/destructive decision ALWAYS parks blocked, never auto-answered.
- **Atomic lock for the central turn.** The merge / cleanup / base-advance that only the orchestrator may
  do uses the atomic `mkdir` lock from `_shared/mala-pata-platform.md` (`<lock-acquire>`/`<lock-release>`),
  not an advisory check — two waves or two orchestrators cannot both own the central delivery. One central
  single-suite-run owner, post-merge.
- **Restricted edit-surface (makes "never live inside a phase cycle" verifiable).** The orchestrator writes
  NO source code: it only creates worktrees, launches tabs, reads markers, merges, renumbers migrations and
  cleans up. It never edits a phase's files — that is the phase tab's job inside its own worktree.
- **Recovery (a merged phase is immutable).** A defect found after a phase merged re-enters through
  `/mala-pata-triage` (or `/mala-pata-bug` for an unknown cause) as a NEW unit — never an in-place fix on
  the merged result. Every landed change stays traceable to its own cycle.

## Requirements (orchestrate, do not reinvent)

mala-pata orchestrates community tools — it does not reimplement them. Check at startup:

- **Mandatory** (no fallback — if missing, STOP and ask to install it, do not start):
  - `git` — live state, isolated worktrees, merges, cleanup. Install: always present; requires no installation.
  - `gentle-ai` — ODD/SDD engine + RDD per commit (run inside each tab). Install: `brew install gentleman-programming/tap/gentle-ai`.
- **Recommended** (with fallback — if missing, warn in one line and continue degraded):
  - `gh` (or the project's PR CLI, e.g. `az repos`) — PR status, CI and merge. Fallback: derive readiness from branches and commits only, flag that PRs were not queried, and hand the merge to the human. Install: `brew install gh`.
  - `engram` — optional continuity pointer. NOT used for state: the roadmap `.md` + live git are the only two sources. Install: comes with gentle-ai (`brew install gentleman-programming/tap/gentle-ai`).

Check: `command -v <tool>` (CLI) or `claude mcp list` (MCP, e.g. serena). If a mandatory tool is missing, do not continue.

## Hard rule #0 — PER-PHASE GATE: done-aware, route-accurate (never refuse the whole roadmap)

> **Loops always need a human.** A loop (SDD) stops at a human gate at every phase, so it cannot be batch-automated — but that is a property of a PHASE, not of the roadmap. Apply `_shared/mala-pata-route-resolution.md` verbatim (order, route-resolution tiers, partition, outcomes); it is the single source of truth and this skill does not restate it. Never emit a "Refused" report and never run a wave "around" a loop silently.

After loading the roadmap (Step 0) and deriving live state (Round step 1): drop `✓ done` phases, resolve each remaining code phase's actual route and `Route source` (`kickoff` | `forecast`), run waves over the orchestrable phases only, and list the needs-human phases in the Round 1 report as `⚑ needs a human` (their dependents stay `✗ blocked`, Note `waits for phase <n>`). Zero non-done phases → the final report. Orchestrable set empty and needs-human non-empty → STOP with the `Needs you` report (BLUF + table as in `/mala-pata-roadmap-orchestrate` Step 4), no wave. Emit these labels verbatim in English.

**Runtime guard (kept).** The resolved route may still be provisional (`forecast`) and triage re-decides on arrival. If triage upgrades a phase to loop at execution time (Round step 3), **PAUSE that phase, do NOT auto-run it**, and hand it to the human: report it as `⚑ needs a human` (Note `became loop at triage`) and tell the human to drive it with `/mala-pata-loop` + `/mala-pata-loop-start`. The other orchestrable phases of the wave still proceed; the loop phase's dependents stay blocked until the human merges it.

## Step 0 — Load the roadmap, confirm, cache choices

- Resolve the project root: `git -C <cwd> rev-parse --show-toplevel`. Resolve the roadmap exactly as `/mala-pata-roadmap` writes it and `/mala-pata-roadmap-radar` reads it: **slug** → `<repo-root>/mala-pata/roadmap/<slug>.md` (folder `roadmap`, singular); a path → `Read` directly; a **domain** → the `mala-pata/roadmap/*.md` whose frontmatter `domain:` matches (never mix domains; several candidates → ask which, one question, stop and wait). No match → do not invent phases; ask for the path.
- Extract per phase: `#`, name, `slug` (the stable change-name), `Kind` (`code`/`ops`), `Tentative route`, `Depends on`, `Deferrable?`, and for ops phases `Verify` / `Status` / `Evidence`; plus `Parallelizable: {…}` and `Deferred: {…}` from the DAG closing.
- **Base confirmation — ALWAYS, once**: confirm the integration branch (`main` / `development` / whichever the repo uses; the roadmap's durable branch) and wait for a SINGLE OK.
- **Delivery strategy — ask once, cache for the whole run**: `ask-on-risk` (default, **attended** — pauses at each wave's merge gate so you decide) / `auto-chain` (**fire-and-forget** — merges autonomously with no per-wave prompt, so you run it and walk away and come back to the whole roadmap implemented) / `single-pr` / `exception-ok`. It governs the central merge gate (Round step 5). State plainly which one gives unattended completion (`auto-chain`) so the human picks knowingly.
  - **Unattended run (`auto-chain`) — what STILL parks for you** (irreducibly human; the run finishes everything else and lists these at the end, never blocking the rest): an `ops` phase (external infra — you attest it), a phase triage upgrades to loop, an RDD medium/high consent while RDD is ON, a medium/high-delicacy smoke (delicacy per `_shared/mala-pata-delicacy.md`), and any red CI / conflict. To minimize parking before you walk away, YOU may disable RDD (`gentle-ai review mode disable`) and keep smoke delicacy low — your switches, never toggled automatically.
- **Deferred phases** (`Deferrable? = yes`) are NOT started unless the human promotes them; core phases (`no`) run first. Say which are deferred in the first report.
- **Stateless by design**: nothing is stored between rounds. Each round re-derives from the `.md` + live git, so re-invoking this skill with the same slug RESUMES it.

## The hybrid-by-waves delivery contract (route-aware)

Each round N:

### Round step 1 — Derive the READY wave LIVE against git
Reuse `/mala-pata-roadmap-radar` verbatim for state: `git -C <ABS-repo> fetch --all --prune`, confirm the integration branch + SHA, then per phase — **code**: `done` by ANY git signal (`Mala-Pata-Phase: <slug>` trailer on an integration commit — optional, merged PR, branch merged or slug commit ancestor via `git merge-base --is-ancestor`, delivering artifact, recorded sha) `[git]`; `in progress` = live branch/OPEN PR not merged; `pending` = zero evidence; `? unbound` = work exists but not tied to the slug (STOP and ask, never a false pending); `blocked` = pending with an unfinished dependency. **ops**: `done` = declared `Status: done` + `Evidence` `[attested]`; otherwise pending; never pending/blocked for lacking a git artifact.

A phase is **READY** when it is `pending` (or `in progress` with a missing tab — see Step 4 resume), orchestrable (not needs-human per Hard rule #0), not deferred, and **every dependency is MERGED** (code `done` observed in git, or ops `done` attested) — a PR-ready dependency is NOT enough. The **wave** = all READY phases that are **mutually parallelizable**: they appear together in the roadmap's `Parallelizable: {…}` AND have no shared file (intersect each phase's `IN` border) AND no migration-number conflict. Conflicting READY phases are **serialized across rounds**, core / highest fan-in first, and the round report says which waits and why.

No READY phase and some blocked → report who waits for whom (including `⚑ needs a human` phases) and STOP. Every non-deferred phase `done` → final report.

### Round step 2 — Ops phases: PAUSE and ask the human to attest
A `Kind: ops` phase has **NO code cycle, NO worktree, NO tab**. When an ops phase is in the wave (ready, or blocking dependents), the orchestrator **PAUSES** and shows the phase's `Verify` (URL / command / health check). Ask the human to perform it and attest: `Status: done` with `Evidence` (env URL / project id / health 200 / date). **Attested without evidence is NOT done.** On attestation, write ONLY that phase's `Status` and `Evidence` fields into the roadmap `.md` in the working tree (write-only, **no commit** — same rule as `/mala-pata-roadmap`; tell the human the durable branch it belongs on), tag it `[attested]`, and its dependents become ready in the same round derivation. Never run the ops step yourself and never invent evidence. Code phases of the wave that do not depend on the ops phase launch without waiting.

### Round step 3 — Route each code phase through triage, then launch the wave IN PARALLEL
For each READY code phase, run `/mala-pata-triage <slug>` **in this orchestrator session, once, decision only** (triage creates nothing). Hand it the phase's forecast route, `IN`/`OUT`, DoD and open decision as the draft, so it re-decides with the CURRENT state of the repo and of the already-merged phases. A phase forecast as organic may reveal complexity and arrive as loop (see the Runtime guard: park, never auto-run). Then, **strategy-aware**: under `ask-on-risk` show the resolved routes in ONE confirmation line per wave and wait for a SINGLE OK; under `auto-chain` (fire-and-forget) **decide and go** — report the resolved routes and launch without waiting (the upfront auto-chain choice is the standing OK):

| Phase | Forecast route | Resolved lane | Why it changed |
|---|---|---|---|

Then launch (Steps 1–3 below): **one worktree per code phase at `origin/<base>`, one tab per phase**, the tab command by the resolved lane:
- **shot** → `/mala-pata-shot <slug>` — runs inline on the phase's pre-created worktree and branch (no ceremony; commit, then stop).
- **organic** → `/mala-pata-organic <slug>` (writes the kickoff from the triage draft) then `/mala-pata-organic-start <slug>`.
- **loop** → NOT dispatched: there is no `triage → loop → loop-start` path. The phase is paused and handed to the human (Runtime guard); a phase already excluded by Hard rule #0 is never sent through triage-to-launch.

Each tab runs its FULL cycle, including **per-commit RDD in-tab** (organic/shot) and the **phase smoke when the change needs it** (the lane-start's own gate decides applicability). **Each tab STOPS at its PR-ready gate: it does NOT merge and does NOT clean up** — merge and cleanup are central. The launch prompt carries that directive (Step 3), and ALSO directs each tab to write its **phase-status marker** as its LAST action at PR-ready (or on park/fail) per `_shared/mala-pata-phase-status.md` — that marker is the signal this orchestrator waits on (its presence = the tab finished; its `handoff` carries the "For the orchestrator" notes).

### Round step 4 — WAIT for the wave to reach PR-ready (phase-status markers + git)
You do NOT answer in-tab gates and you do NOT follow the cycles. You **observe**. The **primary signal** is each phase's **phase-status marker** `<ABS-worktree>/mala-pata/.phase-status.json` (`_shared/mala-pata-phase-status.md`): its presence means the tab finished, and its `status` (`pr-ready` / `parked` / `failed`) + `handoff` drive the merge gate directly — no need to read the tab's scrollback. Corroborate `pr-ready` against git with `/mala-pata-roadmap-radar`'s readiness logic. A code phase is PR-ready when its marker says `pr-ready` AND all hold, with absolute paths:
- its branch has its work-unit commits ahead of `origin/<base>` carrying the `Mala-Pata-Phase: <slug>` trailer (`git -C <ABS-repo> log origin/<base>..<branch> --format=%B`);
- its worktree is clean (`git -C <ABS-worktree> status --porcelain` empty);
- its feature-doc (if any) has no unchecked task, (read via `git -C <ABS-repo> show <branch>:<path>`);
- an open PR exists for the branch (`gh pr list --head <branch>`), or `gh` is missing and the tab reports it stopped at its gate.

**Strategy-aware waiting**: under `auto-chain` (fire-and-forget) the orchestrator **polls AUTONOMOUSLY** at a bounded cadence using the runtime's wait/schedule mechanism — it does NOT wait for the human to say the tabs are ready; it keeps measuring until each phase is PR-ready or parked, then proceeds to the central delivery on its own. Under `ask-on-risk` re-measure at a bounded cadence or when the human says the tabs are ready. **Never busy-loop.** A tab stopped on a non-PR-ready gate (red verify, smoke "No", open decision, RDD consent pending) is shown `◐ partial: <reason>`, is NOT merged, and the rest of the wave proceeds; its dependents stay blocked (under auto-chain this becomes a PARK, reported at the end — the run never hangs waiting on it). Resume: a phase `in progress` whose tab is gone gets a fresh tab on its existing worktree, re-running its lane-start (which resumes) — never a second worktree.

### Round step 5 — CENTRAL delivery for the wave (one place)
**Merge gate.** Present ONE table of the wave's PR-ready phases, with each one's smoke verdict and RDD outcome **collected from the branch's own evidence**:
- **Smoke verdict**: `mala-pata/walkthroughs/<slug>/evidence/` on the branch (via `git show`, never by `cd` into another worktree), the feature-doc/summary smoke row, or `∅ n/a` when the gate did not apply. **You COLLECT and SHOW it; you never decide smoke yourself** — "smoke when necessary" is satisfied in-tab.
- **RDD outcome**: per-task assess outcomes from the feature-doc (`granted` / `declined` / `passive` / `under budget` / `already reviewed` / `unavailable`) and the commit trailers (`Mala-Pata-Lane`).
- **Standard-gate verdict**: each marker's `gate` field (`_shared/mala-pata-phase-status.md`) — `grounded` / `missing-created` / `missing-iceboxed` / `n/a`. **Informational, never a merge blocker** (the gate resolved in-tab at the lane start); surface it so a `missing-iceboxed` standard gap is visible at merge.
- **CI / mergeability**: `gh pr checks`, `gh pr view --json mergeable` (red CI or conflicts → not offered for merge).

Relay the merge decision per the **cached delivery strategy**:
- `ask-on-risk` (attended) — one table, the human OKs all / a subset / none; any phase with non-green smoke, `unavailable`/`declined` RDD, red CI or conflicts is flagged and not offered by default.
- `auto-chain` (fire-and-forget) — **NO per-wave prompt**; the upfront choice of auto-chain IS the standing authorization. After one OK on the chain strategy (`stacked-to-main` or `feature-branch-chain`, resolve the `chained-pr` skill by registry name), the orchestrator merges AUTONOMOUSLY every phase that passes the safe-to-auto-merge checklist, in order, slicing automatically, and PARKS the rest (park-and-continue).
- `single-pr` — consolidate with a recorded `size:exception`; `exception-ok` — record the size exception and merge.

**Safe-to-auto-merge checklist (auto-chain only).** A PR-ready phase merges WITHOUT a prompt only when ALL hold: CI green and no conflicts; smoke passed by assertions at low delicacy, or `∅ n/a`; every commit's RDD is `granted+acknowledged` / `passive` / `under budget` / `already reviewed` (NOT `declined`, NOT `unavailable`, NOT awaiting consent); the resolved lane is shot/organic (not triage→loop); the phase is not `ops`. If ANY is false → **PARK** it.

**Park-and-continue.** A parked phase is NOT merged and NOT cleaned, but it NEVER blocks the rest: its independent siblings still merge and the run continues to the end; only its own dependents wait. The final report lists every parked phase with its reason (`ops attest` / `became loop` / `RDD consent pending` / `smoke delicacy` / `red CI` / `conflict`) and how to resume (attest / run the loop by hand / answer the in-tab gate, then re-invoke this skill). **Non-negotiable floor in EVERY strategy: never merge red CI or conflicts, never merge a phase whose smoke failed or whose RDD was declined, never force.**

**Merge order**: dependency order, then highest fan-in, then smallest first. **Migrations** (sibling of `/mala-pata-loop-start` 4.1-bis): right before each merge re-measure git — list numbers occupied in `origin/<base>` AND in sibling in-flight branches (`git ls-tree -r --name-only <branch> -- <migrations-folder>`, never count files on disk). Provisional number still free → confirm; a sibling took it → renumber to the next free one with the stack's mechanism (a chained-state migrator regenerates, it does not rename), re-run the round-trip, then merge. After each merge `git -C <ABS-repo> fetch origin <base>`. The landing commit carries `Mala-Pata-Phase`, `Mala-Pata-Domain`, `Mala-Pata-Roadmap: <slug>`, `Mala-Pata-Lane`.

**CI after merge (sibling of 4.4)**: actively check the run (`gh run list` / `gh run view`, or the project's tool); ALL stages green before cleanup. Red → STOP with the failing step's log, do not clean that phase; dependents stay blocked.

**Cleanup (central, after each phase merges and CI is green)** — from OUTSIDE the worktree (you run in the main repo): kill background processes the tab left, `git -C <ABS-repo> worktree remove <ABS-worktree>` + `git -C <ABS-repo> worktree prune`, delete the merged branch local (`git branch -d`, never `-D`) and remote (`git push origin --delete <branch>`, unless already removed by `--delete-source-branch`). **Seeds STAY** (never wipe the shared test DB); remove only **cycle-only fixtures** provably this run's (change-scoped namespace/ids/run-tag; a throwaway DB/schema the cycle created); ownership not provable → leave and report. Never clean a phase whose merge did not reach green. **Close finished tabs** (teardown of `_shared/mala-pata-wave-launch.md`): `<tab-close>` a tab whose `.phase-status.json` is `pr-ready` AND whose phase merged this delivery, then release its governor slot (`<local-sem-release>`); KEEP + list any tab that is `parked`/`failed`, `smoke: needs-human`, has `parked_decisions`, or was held at the merge gate — default KEEP on any doubt, never close a report the human must read. Report in one line what was removed vs kept, plus `tabs: closed <n> (merged, captured) · kept <m> open — <phase>: <why>`.

**Advance the base / boundary.** After the wave's merges `fetch` again; the next round derives readiness from the NEW `origin/<base>`, and its worktrees are created off the post-merge integration state.

### Round step 6 — Next round until done
Loop to Round step 1 until every non-deferred phase is `done`, or a dependency stays blocked (report and stop). Print the final report (Step 4).

## Step 1 — One worktree per code phase (real isolation)
For each code phase of the wave, sequentially (so as not to lock the git index): the phase's change-name is its `slug`; the branch is `<type>/<slug>` with the type from the triage result (`feature|fix|hotfix|refactor|chore|docs|release`; when a kickoff already exists, read `branch:`/`worktree:` from its frontmatter and use them verbatim). **ALWAYS your own worktree and your own new branch** — never an integration branch, never another phase's worktree:
```
git -C <ABS-repo> worktree add <ABS-repo>-worktrees/<slug> -b <type>/<slug> <base>
```
Then link the stack's untracked deps by running `bash ~/.agent-skills/_shared/link-worktree-deps.sh <ABS-repo> <ABS-wt>` — it links `.env`/`node_modules` WITHOUT naming them on the command line, so a Read/Edit(.env) deny never blocks it (deterministic, no manual `!` step; `_shared/link-worktree-deps.sh`). Verify with a plain `ls -la <wt>`. The lane runs in this pre-created worktree (`organic-start` resumes in its own worktree; any kickoff the lane writes lands inside it and rides in the phase's PR).

**Drifted worktree check (one line, before operating)**: confirm the worktree is at its canonical path `<ABS-repo>-worktrees/<slug>` and that `git worktree list` shows it there, resolving on disk. If the registered id != the folder, or the path does not resolve (someone renamed it with `mv`), warn and offer `git worktree repair <path>` (or `git worktree prune` if deleted) before continuing. **NEVER use `mv` to rename a worktree** — use `git worktree move`.

## Step 2 — Anti-stale: advance the worktrees to origin/<base> (MANDATORY, every round)
`git worktree add` bases the worktree on your LOCAL `<base>`, which is usually **behind** origin. BEFORE opening the tabs:
```
git -C <ABS-repo> fetch origin <base>
# for each newly created worktree (no commits → clean ff, history untouched):
git -C <ABS-repo>-worktrees/<slug> merge --ff-only origin/<base>
```
Verify each worktree ends at `origin/<base>` (`git -C <wt> rev-parse --short HEAD`). If a worktree already had commits and the ff failed, STOP and warn (do not force). `ff-only` is the only advance allowed.

## Step 3 — Launch the wave as Warp tabs (one agent session per code phase; macOS or Linux)
- `<agent>` = the CLI this orchestrator runs on (`claude` or `codex`, the Agents table of the wave-launch procedure); verify it is in PATH (`command -v <agent>`). The tab color comes from the agent (claude → red, codex → white), never from the wave or the lane.
- Run the shared procedure in `_shared/mala-pata-wave-launch.md` under the running agent's skills root (`~/.claude/skills/` for Claude, `~/.codex/skills/` for Codex), resolving its OS primitives from `_shared/mala-pata-platform.md` (prompt files, tab configs, validate, open, verify, fallback, cleanup, launch table). `<run-id>` = `<slug>-r<N>-<epoch-seconds>` (unique per run; tab configs are `mpl-<run-id>-<slug>`); one tab per code phase, ops phases get NO tab; each `<worktree>` is the ABSOLUTE worktree path, never the main repo. Resolve each tab's `<model>`/`<effort>` from the phase's RESOLVED lane tier per `_shared/mala-pata-model-policy.md` (project `model_tiers` override → default; orchestrated lanes shot/organic are `standard`); omit the flag when unresolved (fail-open). **Apply the resource governor** (`_shared/mala-pata-ci-topology.md`): read the `ci` block from `mala-pata/project-policy.md`, acquire a machine-wide semaphore slot (`<local-sem-acquire>`, `N = local_heavy_slots`, default 2) before launching each code phase's tab and release it when that phase reaches PR-ready; ONLY when `ci.runners: self-hosted-local` also wait for `<cpu-idle> ≥ cpu_idle_floor` before the next open; emit the `governor: slot <i>/<N> · cpu-idle <X>%` marker. CI-topology-aware and FAIL-OPEN (cloud/remote → semaphore as host hygiene, no CPU gate; unreadable → open anyway).
- **Per-tab prompt** (written verbatim to the phase's `.prompt` file; depends on the RESOLVED lane):
  - organic: `Run /mala-pata-organic <phase-slug> with the triage draft, then /mala-pata-organic-start <phase-slug>. wave-mode: this phase is run by /mala-pata-roadmap-orchestrate-start. Run the FULL cycle including per-commit RDD and the smoke gate. At the destination gate choose open a PR (never merge directly); STOP at PR-ready (green CI, PR open, worktree clean). Do NOT merge, do NOT run cleanup 4.5 — the orchestrator merges and cleans centrally.`
  - shot: `Run /mala-pata-shot <phase-slug>. wave-mode: commit on this worktree's branch, open a PR, STOP at PR-ready; do NOT merge nor clean up.`
- **Worktree moved/renamed = relaunch, do not fix on the fly.** Sessions stay anchored to the old path; close and relaunch with the new `directory`.

## Step 4 — Reports (emit at each round boundary)

> **Canonical output contract.** Apply `_shared/mala-pata-output-contract.md`: each report is tables + fixed blocks, NO narrative; reason INTERNALLY and emit ONLY the block (nothing before/after); run the pre-emit self-check.

**Launch report.** BLUF first: `Launched <n>/<n> sessions · <o> ops paused · round <N> · launch: <warp-tab|warp-window|terminal|manual counts>` (or `✗ partial: <which failed and why>`). One row per phase of the wave:

| Phase | Kind | Resolved lane | Branch | Worktree | At origin/<base> | Tab | Merge order |
|---|---|---|---|---|---|---|---|
| <slug> | code | organic | <type>/<slug> | <ABS-worktree> | ✓ <short-sha> | <title> | <1st / 2nd / …> |
| <slug> | ops | — | — | — | — | ○ awaiting attestation | — |

**Readiness report** (while waiting). BLUF: `Round <N>: <r>/<n> PR-ready · <p> in progress · <o> ops pending · <b> blocked`.

| Phase | Status | Evidence |
|---|---|---|
| <slug> | ✓ PR-ready / ◐ in progress / ○ pending / ✗ blocked: <reason> | <commits ahead [git] · PR #<n> · clean worktree> / <env URL, health, date [attested]> |

**Merge-gate report** (Round step 5). BLUF: `Merge gate: <n> PR-ready · <m> offered · strategy <ask-on-risk|auto-chain|single-pr|exception-ok>`.

| Phase | Lane | PR | Smoke verdict | RDD outcome | CI | Migration | Merge decision |
|---|---|---|---|---|---|---|---|
| <slug> | organic | #<n> | ✓ OK <evidence path> / ∅ n/a | passive / granted+acknowledged / declined / unavailable / ∅ n/a | GREEN / RED | provisional <N> ✓ free / renumbered <M> / ∅ | merge / hold: <reason> |

**Final report.** BLUF: `Result: ✓ complete · <d>/<N> phases done · <r> rounds` (or `◐ partial` / `✗ blocked` with the reason; deferred phases are listed as `○ pending (deferred)`, not failures).

| # | Phase | Round | Status | Evidence |
|---|---|---|---|---|
| 1 | <slug> | 1 | ✓ done / ◐ partial: <reason> / ✗ blocked: <reason> / ⚑ needs a human / ○ pending | merge <sha> [git] · CI GREEN · worktree+branch removed / <URL, health 200, date> [attested] |

**No false green**: never mark `✓ done` over a red pipeline or an unmerged PR. Offer `mala-pata-roadmap-radar` for the pure status view.

**Emit this block's structural labels verbatim in English** — the BLUF lines and every table header (`Phase`, `Kind`, `Resolved lane`, `Forecast route`, `Why it changed`, `Branch`, `Worktree`, `At origin/<base>`, `Tab`, `Merge order`, `Status`, `Evidence`, `PR`, `Smoke verdict`, `RDD outcome`, `CI`, `Migration`, `Merge decision`, `Round`, `Lane`, `Route (actual)`, `Route source`) and the state values (`✓ done`, `◐ partial`, `✗ blocked`, `○ pending`, `⚑ needs a human`) stay English; only the values follow the conversation language.

## Hard rules
- **Route-aware, triage-first.** Every code phase passes `/mala-pata-triage` on arrival; the resolved lane (not the roadmap forecast) picks the tab command. Never skip triage "because the roadmap already said organic"; a phase triage upgrades to loop is paused for the human, never auto-run.
- **Per-phase gate (Hard rule #0) and run-time guard.** Done phases are skipped; loop / unconfirmed-loop phases are excluded as `⚑ needs a human`, never a whole-roadmap refusal; a phase that becomes loop at triage is paused as `⚑ needs a human` (became loop at triage) while the other orchestrable phases proceed.
- **LAUNCH THE COMPLETE READY WAVE** in parallel — conflicts are serialized across rounds (decided at derivation, reported), never by silently trimming a launched wave.
- **Anti-stale ALWAYS** (Step 2): no worktree is launched without being at `origin/<base>`, in every round.
- **Readiness = MERGED (code, observed in git) or ATTESTED with evidence (ops).** A PR-ready dependency does not make its dependent ready.
- **Ops phases are never executed by you**: pause, show `Verify`, require `Status` + `Evidence`; attested-without-evidence is not done.
- **RDD and smoke stay in the tab.** You never run `gentle-ai review`, never run the smoke, never answer an in-tab gate; you only collect and show their outcomes.
- **Merge authorization is strategy-aware**: `ask-on-risk` needs the human's explicit OK per wave; `auto-chain` merges autonomously by the safe-to-auto-merge checklist (the upfront auto-chain choice is the standing OK) and parks the rest. In EVERY strategy: never merge red CI or conflicts, never merge a phase whose smoke failed or whose RDD was declined, never forced; `ff-only` and `fetch` are the only worktree advance; never `reset --hard` or forced `rebase`.
- **Migration numbers are provisional**: first to merge keeps it, the others renumber on integration; the truth is git, never a registry.
- **Cleanup only after merge + green CI**, from outside the worktree, `git branch -d` never `-D`, seeds kept, cycle-only fixtures removed only when provably this run's.
- **Roadmap edits are limited to an attested ops phase's `Status`/`Evidence`**, write-only, never committed by you.
- ABSOLUTE paths in every git/worktree/launch command and tab config; relative only when talking to the user; slug-first.

## What it does NOT do
- It does not run any lane cycle, RDD, or smoke — each tab's lane-start does.
- It does not run loop phases: they are excluded or paused and handed to the human (`/mala-pata-loop` + `/mala-pata-loop-start`); the rest of the roadmap still runs.
- It does not plan (that is `/mala-pata-roadmap-orchestrate`) nor build the roadmap (that is `/mala-pata-roadmap`).
- It does not execute `Kind: ops` phases or fabricate their evidence.
- It does not start deferred phases unless the human promotes them.
- It does not answer in-tab gates, decide smoke, or invent evidence for the merge table.
- It does not wipe the shared test DB, delete seeds, or push/force the base branch.
- It does not read engram for state: roadmap `.md` + live git only.

## Runtime compatibility
The Warp/Claude block (Step 3) only runs when the runtime is an agent listed in the wave-launch Agents table (claude, codex) with Warp, on macOS or Linux. Otherwise: create the worktrees + anti-stale and return, per worktree, the resolved lane's commands (`/mala-pata-organic <slug>` + `/mala-pata-organic-start <slug>`, or `/mala-pata-shot <slug>`) with the wave-mode directive; do not invoke an agent CLI, Warp or skills-root paths that do not apply. The readiness derivation, triage, ops attestation, the merge-gate table, the central merges and the cleanup are portable git/`gh` work and run on any CLI.

**Structure:** house method (route-aware batch worktree + Warp launch + hybrid-by-waves central delivery).
