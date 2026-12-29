---
name: mala-pata-loop-start
cognitive_tier: standard
description: Starts and runs the SDD CYCLE from the kickoff that /mala-pata-loop left (by its slug) — explore → propose → spec → design → tasks → preview → apply → verify → archive, one phase at a time (sequential, spec and design NOT in parallel), interactive with a gate per phase. Preview is a MANDATORY human gate between tasks and apply (plain-language walkthrough + anti-duplication). The init is guaranteed by /mala-pata-loop (once per project). Planning goes BEFORE touching code. The brief is input to the cycle, NOT an order to implement directly. Trigger — "arrancá el SDD de este kickoff", "corré el ciclo de <kickoff.md>", "/mala-pata-loop-start <slug>".
license: Apache-2.0
metadata:
  author: matteoquintero
  version: "1.32.0"
---

# /mala-pata-loop-start — Runs the SDD CYCLE from a kickoff file

Kickoff: **input delivered by the CLI**

Your job: read the *kickoff* that `/mala-pata-loop` left and **run the COMPLETE SDD CYCLE, phase by phase, ONE AT A TIME (sequential, never in parallel)**:

`explore → propose → spec → design → tasks → preview → apply → verify → archive`

(The *init* —once per project— was already guaranteed by `/mala-pata-loop`. The *explore* here **goes deeper into the real code of the worktree**; the kickoff was only the high-level reinterpretation.) Each phase closes with **summary + PAUSE** waiting for OK before the next one. All the planning (explore→propose→spec→design→tasks) goes **before** writing a single line of code.

> **Hard rule #1 — do NOT implement directly.** It is forbidden to write code, migrations or create implementation files **before the PREVIEW is approved** (the final gate before code: tasks first, then preview). The brief's "phase plan" is material for the Tasks phase, NOT the signal to start coding. If you catch yourself exploring in order to "go solving the task", stop: you are skipping the cycle.
> **Hard rule #2 — ALWAYS your own worktree + your own new branch, even if the brief says to reuse.** The cycle runs in a worktree DEDICATED to this change, on a NEW branch `<type>/<change-name>` created off the `branch_base`. **NEVER in-place on an integration/shared branch, NEVER reusing another feature's worktree — even if the brief's startup command points to an existing worktree or uses an integration branch as the working branch.** If the brief says that, it is WRONG: override — create a fresh worktree of your own off the base with a new branch `<type>/<change-name>`, and warn in one line that you corrected the brief. The `branch_base` does come from the brief as is (it may be `main`/`development` or a feature in progress — you branch off it and consolidate at merge in the closing). From the brief's startup command you reuse the base and the symlinks (`.env`/`node_modules`), not the worktree nor the working branch. **Only valid reuse**: THIS change's OWN worktree (same change-name) on a resume. The only lane that works WITHOUT a worktree is `/mala-pata-shot`. If the brief does not bring base/symlinks, STOP and ask the orchestrator for it.

> **Stack-agnostic.** The concrete examples in this command (`.env`, `node_modules`, `npm`, `TEST_DB_URL`, Storybook, `gh`) are from the Node/Postgres/GitHub stack. **Map them to the project's real stack** (test environment/DB, dependency manager, config/secrets files, component workshop, PR host according to what the project uses). The project's convention rules over any example.

> **Hard rule #3 — ONE interactive preflight, in Step 2.9, before the first phase dispatch.** The loop is self-contained (gentle-ai retired SDD in 4.x): there is NO `sdd-preflight-hook` and NO native validator. Step 2.9 asks the human, ONCE, in the root/parent session, for the cycle's **pace** and **PR strategy** (artifacts are always engram now — nothing to choose there), using the kickoff's `sdd_preflight` block as the recommendation. The other human interactions of the cycle stay the same: base branch confirmation (Step 2.2) and PR/merge destination (Step 4). **RDD now runs per work-unit commit during apply** (Step 3 phase 7), under the user's switch — the same per-commit code review as the organic lane (preview reviews the plan, RDD reviews the code; it is a per-commit review, NOT a pre-cycle or close gate). No additional PRE-CYCLE gates beyond these three (preflight, base branch, PR/merge destination) — if you think of building an additional selection menu before starting the cycle, it is a sign that you are adding something outside this skill. The in-cycle gates (preview, smoke, cleanup, migration, conflict) are legitimate and unaffected.

> **Hard rule #4 — the objective is defined BEFORE preview, never IN preview. Debate alarm.** Preview exists to review **whether what is going to be done is right**, NOT to discuss **whether the objective is right** — the WHAT already had to be closed in explore/propose/spec. During the planning phases (explore→spec), if you notice that the WHAT is **being debated a lot** — questions about the objective keep coming back, the scope moves, "and this too?" questions appear that do not close, or the same decision is re-discussed more than once — that is the signal that **the objective was not well defined** (red cards that slipped through `/mala-pata-loop`'s gate, see its Step 0). Do NOT keep pushing forward: **send the cycle back to explore or propose** to fix the WHAT again, and only when it is closed do you continue. An objective with the WHAT still under discussion **CANNOT reach preview**. This is not re-running phases for fun — planning on a moving objective guarantees throwing the plan away later.

> **Canonical standard-grounding rule (advisory).** Apply `_shared/mala-pata-standard-grounding.md` where applicable: prefer the project's `approved` captured standard when producing a DoD, kickoff, implementation or QA scenario (resolve via the two-level `mala-pata/standards/` structure, flat fallback; `approved` only). A nudge, not a gate; a NEW convention still goes through `/mala-pata-triage`'s new-standard permission; proceed best-effort if none covers it.

## Requirements (orchestrate, don't reinvent)

mala-pata orchestrates community tools — it does not reimplement them. Check at startup:

- **Required**: none. The SDD phases are mala-pata-owned skills (`mala-pata-sdd-*`) run via general delegation — no gentle-ai `sdd-*` agents, no native SDD engine, no preflight hook.
- **Recommended** (with fallback — if missing, warn in one line and continue degraded):
  - `codegraph` — code graph (anchoring and structure). Fallback: grep/Read. Install: global npm CLI; per-project init with `gentle-ai codegraph init --cwd <repo>`.
  - `serena` — symbol-level navigation and editing. Fallback: codegraph/grep. Install: `uv tool install -p 3.13 serena-agent && serena setup claude-code`.
  - `engram` — persistent memory; the SDD artifacts live in engram topics `sdd/<change-name>/*`. Fallback: keep artifacts inline and warn; the kickoff file is the source. Install: ships with gentle-ai (`brew install gentleman-programming/tap/gentle-ai`).

Check: `command -v <tool>` (CLI) or `claude mcp list` (MCP, e.g. serena). If a required one is missing, do not continue.

## Step 1 — Load the brief

**Current format (default)**: the `input delivered by the CLI` is normally just the **change-name / slug**, which resolves to `<repo-root>/mala-pata/kickoffs/<change-name>.md` (`git -C <cwd> rev-parse --show-toplevel`); an absolute path also works. **Prefer the slug — the full path is a pain, you do not need it.**

1. If the input is an absolute path (starts with `/`) → `Read` directly on that file. If the file does not exist → **STOP** and ask for the correct path. Do not invent the context.
1.5. **Method-rules paths**: the kickoff's "Method rules" section lists `references/profiles/_base.md` and `references/profiles/<perfil>.md`, relative to the `mala-pata-loop` skill directory. Resolve them against the installed skill dir (e.g. `~/.agent-skills/mala-pata-loop/references/profiles/` or `~/.claude/skills/mala-pata-loop/references/profiles/`), not against the cwd/worktree, and `Read` them.
2. Read the frontmatter (change_name, profile, project, domain, roadmap, research, branch, branch_base, `execution_strategy` (default `none`), `kind` (default `feature`), worktree, depends_on, parallelizable_with, migrations_reserved) and the WHOLE body: method rules, project context, contract, technical reinterpretation, architecture, conditional skills, **open decisions**, phase plan, Definition of Done.

**Legacy format (kickoffs created before this change — only for compatibility, do not use it for new kickoffs)**: if the input is NOT an absolute path, it may come as **(a)** an engram id (`#1234` or `1234`), **(b)** a topic_key (`sdd/<change-name>/kickoff`), or **(c)** the old combined format `sdd/<change-name>/kickoff · engram #<id>`.
3. With `#<number>` (cases a/c) → `mem_get_observation(id: <number>)` DIRECTLY, never `mem_search`.
4. With a pure topic_key (case b) → `mem_search` by the topic_key → `mem_get_observation`. If what it returns is the **new light pointer** (`Kickoff in file: <path>`) instead of the full content → follow that path and go to point 1.
5. **One-shot auto-migration**: if through the legacy route you obtained the FULL content from engram (pre-migration kickoff), write it to the new format (`mala-pata/kickoffs/<change-name>.md`) and update the engram observation to the one-line pointer — that way that kickoff is migrated and next time it enters through the normal route. Then continue with that file.
6. If nothing is found → **STOP** and ask for the correct identifier.

**Resuming an SDD paused in Preview**: as soon as the brief is loaded, check `mem_search("sdd/<change-name>/state")`. If the EXACT item says `paused-at-preview` (left by `mala-pata-sdd-preview`'s "Stop" gate) → do NOT re-run the planning phases: do the Step 2 preflight and jump DIRECTLY to the Preview gate (Step 3, phase 6) re-presenting the already-persisted `sdd/<change-name>/preview` artifact. The resume always goes through here (there is no native continue command). If instead the EXACT item says `objective-not-ready-at-preview` (objective bounce from the preview, see Hard rule #4 and `mala-pata-sdd-preview`) → the WHAT was left open: **do NOT jump to preview**; do the preflight and **re-enter through explore/propose** to redefine the objective before advancing again.

## Step 2 — Preflight + environment preparation (following the brief, without deciding)
1. **Are you already in the brief's worktree?** `git branch --show-current`. If it matches the brief's branch → jump to point 5.
2. **Base branch confirmation — ALWAYS ask before creating the worktree**: the brief carries the base in its frontmatter (`branch_base`), already proposed in the kickoff. Before running the startup command, **confirm it with the human in one line** ("worktree off `<base>` — go ahead?"). Any branch is valid with the OK — `main`/`development` (integration default) or a feature in progress if the work builds on it. **Do not block because of the branch** (that rigidity already broke real startups, e.g. a base like `feature/<name>`); what is forbidden is creating the worktree WITHOUT confirming. With the OK you continue to point 3; if the human corrects the base, update the kickoff's frontmatter before continuing. **Delivery mode:** if `delivery_mode` is `ff-umbrella`, the `branch_base` MUST be the umbrella and MUST match `umbrella/*` — if it does not match `umbrella/*`, STOP (FF is never allowed to `main`/`development`); branching off the umbrella is what lets the feature fast-forward back into it at close (Step 4.2 option c).
3. **If the worktree does not exist or you are on another branch** → **prepare it by running the brief's startup command AS IS** (it creates the worktree off the already-validated base branch + symlinks `.env` and `node_modules`). This is NOT "deciding the environment": it is running what the brief already defined. You only STOP if the brief does not bring a complete startup (no base branch) or if the base did not pass the guard of point 2.
4. **ABSOLUTE paths ALWAYS — never "bare" commands.** The shell's cwd **resets between commands** to your base directory, which is usually the **MAIN REPO, not the worktree** (even if you did `cd`). That is why a `cd <worktree> && …` is valid ONLY for that command, and any `git`/`npm`/write **without an explicit path runs on the main repo** — it mixes your work with that of other branches or sweeps up foreign files that are loose in main's working tree (it really happened: an agent pushed to its feature files from main that another session had left there).
   - Hard rule: **EVERY** command references the worktree by absolute path — `git -C <ABS-worktree> …` (including `add`, `status`, `commit`, `push`, `worktree`, `rev-parse`), `npm --prefix <ABS-worktree> …`, and absolute paths in every read/write.
   - **FORBIDDEN** a bare `git add`/`commit`/`status`/`push`, and forbidden to use `cd <worktree> && git …` as a substitute for `-C`.
   - Before ANY write or commit, confirm which repo you are standing on: `git -C <ABS-worktree> rev-parse --show-toplevel` must return the worktree, not main. If it returns main, STOP: you are about to write in the wrong place.
4.5. **Drifted worktree check (one line, before operating)**: confirm that the worktree is at its canonical path `<ABS-repo>-worktrees/<change-name>` and that `git worktree list` shows it there, resolving on disk. If the registered id != the folder, or the path does not resolve (someone renamed it with `mv`), warn and offer `git worktree repair <path>` (or `git worktree prune` if it was deleted) before continuing. **NEVER use `mv` to rename a worktree** — use `git worktree move`.
5. **Executable environment**: verify that the untracked files the stack needs are resolved in the worktree (config/secrets + dependencies — e.g. `.env` and `node_modules`, or the project's equivalent). If a symlink is missing → recreate it with the same startup command (point 3). Do not run tests/migrations without this. **Test-DB isolation guard (sibling of seed's test-DB-never-prod) — before running ANY test suite:** verify the test settings' DB is ISOLATED from dev and prod (a NAME and host distinct from every real DB) AND the anti-recreation protection is in place (`--reuse-db` for pytest-django, or the stack's equivalent). If the test DB NAME/host COLLIDES with a real DB, or the suite would run WITHOUT that protection (e.g. a `-o addopts=...` that clobbers `--reuse-db`) → **STOP, do NOT run** — the runner can DROP and recreate the DB and destroy real data. Never let it recreate a real database. **Forward this guard to `sdd-apply` / `sdd-verify`** so the cycle's test runs honor it.
6. **Init already done** (guaranteed by `/mala-pata-loop`, once per project) — EXACT EXISTENCE check, not exploration: `mem_search(query: "sdd-init/{project}")` returns several results by fuzzy ranking (other kickoffs/artifacts of the project). **Keep ONLY the item whose title/topic_key is EXACTLY `sdd-init/{project}`; the rest are false positives of the ranking — do NOT read them nor consider them context for this task.** With that exact item: `mem_get_observation` and read `strict_tdd` (if `true`, NON-NEGOTIABLE). If the exact item does NOT appear → warn the orchestrator; do not run the init.
7. **Load EXACTLY the skills the kickoff chose by objective (Step 2 of `/mala-pata-loop`), no more and no less.** Base: `clean-architecture` and `solid` always; `clean-ddd-hexagonal` + `design-patterns` only if the objective touches backend/domain. Conditionals: those in the kickoff's "Additional conditional skills" section (e.g. `database-design`, `ui-ux-pro-max`, `heuristic-evaluation`, `rag-*`, etc. — according to what the kickoff listed for THIS objective). Via the **Skill** tool, one per name (not all in one call); plugin ones use the `plugin:skill` name from the listing. **Do not add skills the kickoff did not choose** — the focused selection was already done when generating the brief; loading extra only adds noise.
8. **Do not explore the code to "go solving"** — only the minimum that the Spec/Design phase needs.
9. **Carry the planning docs into the feature branch (so they land in THIS PR, tied to the commits — no more loose md on base).** The kickoff (and the research it came from) were written **write-only** to the base checkout (`mala-pata/kickoffs/<change-name>.md`, and `mala-pata/research/<slug>.md` if any) and are untracked there; the fresh worktree does not contain them. Move them in and commit them **on the feature branch** — this is NOT the write-only rule being broken: that rule forbids committing to `main`/base (which diverged local main); committing to your OWN worktree branch is safe and is exactly what ties the docs to the PR.
   - **Kickoff**: if `<ABS-repo>/mala-pata/kickoffs/<change-name>.md` exists untracked on base → `mkdir -p <ABS-worktree>/mala-pata/kickoffs` then `mv` it into `<ABS-worktree>/mala-pata/kickoffs/<change-name>.md`. If already in the worktree (resume) or already tracked → nothing to move.
   - **Research**: only if the kickoff frontmatter has `research: <slug>` (not `none`) and `<ABS-repo>/mala-pata/research/<slug>.md` exists untracked → `mkdir -p <ABS-worktree>/mala-pata/research` then `mv` it into `<ABS-worktree>/mala-pata/research/<slug>.md`.
   - **Commit on the feature branch** (ABSOLUTE paths — Step 2 point 4, never bare git): `git -C <ABS-worktree> add mala-pata/kickoffs/<change-name>.md [mala-pata/research/<slug>.md]` then `git -C <ABS-worktree> commit -m "docs(mala-pata): carry planning docs for <change-name> into the feature branch"`. One additive commit, separate from the cycle's apply commits. If nothing was moved, skip the commit.
   - **Update the engram pointer** `sdd/<change-name>/kickoff` to the new worktree path, and tell the human in one line that the docs now ride in this branch's PR (no longer loose on base).

### Step 2.9 — Interactive preflight (pace + PR strategy, once)

Before the **first** phase dispatch (the Explore phase of Step 3), make **ONE** `AskUserQuestion` call, in the root/parent session, with **2** single-select questions — **Pace** and **PR strategy**. This is a mala-pata interactive gate (there is NO hook and NO validator since gentle-ai 4.x retired SDD): it sets how the cycle runs and surfaces the kickoff's recommendation so the human confirms or overrides. Artifacts are always engram, so there is no tracking question.

Read the kickoff frontmatter `sdd_preflight:` block for the recommendation (`pace`, `pr_strategy`; ignore any legacy `artifacts` field). Put the recommendation label in each question's text. If the kickoff has no `sdd_preflight` block, recommend mala-pata's defaults: `Interactive` / `Ask me`.

```
AskUserQuestion({
  questions: [
    {
      question: "Cycle pace — the kickoff recommends: <Interactive|Automatic>",
      header: "Pace",
      multiSelect: false,
      options: [
        { label: "Interactive", description: "Confirm before each SDD phase advances." },
        { label: "Automatic", description: "Advance through SDD phases without per-phase confirmation." }
      ]
    },
    {
      question: "PR strategy — the kickoff recommends: <Ask me|Single PR|Auto>",
      header: "PR strategy",
      multiSelect: false,
      options: [
        { label: "Ask me", description: "Ask before opening a pull request when review risk is high." },
        { label: "Single PR", description: "Deliver the change as a single pull request." },
        { label: "Auto", description: "Chain pull requests automatically as work completes." }
      ]
    }
  ]
})
```

Token→label mapping from `sdd_preflight`: Pace `interactive`→`Interactive`, `automatic`→`Automatic`; PR strategy `ask-on-risk`→`Ask me`, `single-pr`→`Single PR`, `auto-chain`→`Auto`. The recommendation goes in the question text only; the human still chooses.

**Automatic ceiling (enforced rule)**: right after the pace answer, check the profile. FULL / STANDARD may NOT end up Automatic — if the human answered Automatic, clamp the cycle to Interactive and say so in one line (a large objective in auto dams up confirmations at the preview). LITE / MINIMAL may stay Automatic. The preview phase is never automatic in any profile.

With the pace answer (after the ceiling check) and the PR strategy recorded, continue straight to Step 3 (dispatch of the Explore phase).

## Step 2.95 — Entry gate + start table (standard-gate — BEFORE the cycle)

Before dispatching the first phase, run the **blocking entry gate** per `_shared/mala-pata-standard-gate.md` and print the START status table — the DoR twin of the Step 5 close table. The gate uses the surface the kickoff reveals; if Explore later widens the surface, re-check it there. It NEVER re-runs exit/DoD checks.

1. **Standard gate.** Does this change touch a visual/interaction-layout surface a captured standard governs (resolve under `mala-pata/standards/`, `approved` only)? Emit ONE verdict:
   - `grounded` — an `approved` standard covers it → conform the design/work to it, proceed.
   - `missing` — a convention surface with NO `approved` standard → **STOP** and offer the human exactly {create now via `/mala-pata-standards` | freeze a cube via `/mala-pata-icebox` at slug `standards-gaps`, domain = the kickoff `domain`}. Never auto-create, never silently skip. After the choice, proceed with the gap tracked (unless the human defers the work itself).
   - `n/a` — no governed surface → record `n/a — no standard applies`, proceed.
2. **Open doubts (DoD-5).** If the kickoff left any OPEN DECISION unresolved, or the triage draft flagged a field `open:`, surface at least ONE in-lane question for it now and WAIT, before the cycle (additional to the explore/propose discovery — caught at the start).
3. **Print the START table** (labels verbatim English; values follow the conversation language):

   | DoR item | State | Detail |
   |---|---|---|
   | What | ✓ | <objective, one line> |
   | DoD | ✓ | Given <state>, When <action>, Then <result> |
   | Decisions | ✓ | <resolved approach> |
   | Standard gate | <grounded / missing→created / missing→iceboxed / n/a> | standard-gate: <verdict> · <ref / cube / —> |
   | Open doubts | none / asked | <the in-lane question asked, or none> |

   **Frozen start labels** — columns `DoR item` · `State` · `Detail`; rows exactly `What` · `DoD` · `Decisions` · `Standard gate` · `Open doubts`. An orchestrated run also writes the gate verdict to the phase-status marker (`_shared/mala-pata-phase-status.md`, `gate` field).

## Step 3 — SDD CYCLE, one phase at a time (each phase: summary + PAUSE + OK)
Run the phases IN ORDER, **one by one** (never two together, never spec and design in parallel), reusing the project's `sdd-*` skills and persisting each artifact in engram (`sdd/<change-name>/<artifact>`). Do not advance a phase without the user's OK.

**Execution mechanism (do NOT deduce from elsewhere)**: each phase runs via the **Agent** tool with `subagent_type` = the **registered mala-pata agent** for that phase — `mala-pata-sdd-<phase>` (where `<phase>` is the name in parentheses below: explore, propose, spec, design, tasks, apply, verify, archive), and `mala-pata-sdd-preview` for the preview phase. These are mala-pata-owned **dedicated** agents: each `agent.md` carries that phase's tool/model scoping and points at `~/.agent-skills/mala-pata-sdd-<phase>/SKILL.md` + `~/.agent-skills/_shared/mala-pata-sdd-phase-common.md`. There are NO gentle `sdd-*` agents and NO preflight hook. NEVER load a phase SKILL into the current context with the Skill tool (that runs it inline, losing the context isolation apply/verify need). `model` comes from each agent's own `agent.md` (owned, so it survives gentle-ai's sync): propose / design / preview → `opus`, archive / onboard → `haiku`, the rest → `sonnet`. Dispatching by `subagent_type` already applies it; if you pass `model` explicitly, use those values. Do NOT depend on the gentle-managed `## Model Assignments` table in CLAUDE.md (the sync may rewrite it).

1. **Explore** (`sdd-explore`) — investigate the **real code and context of the worktree** to ground the proposal: current state, approaches, risks, what to reuse. Reads the kickoff as input. Does not write code. Persist `sdd/<change-name>/explore`. → **GATE**.
2. **Propose** (`sdd-propose`) — the change's proposal (intent, scope, approach), backed by the explore + kickoff. Persist `sdd/<change-name>/proposal`. → **GATE**.
3. **Spec** (`sdd-spec`) — requirements + scenarios (delta specs). Reads the proposal. Persist `sdd/<change-name>/spec`. → **GATE**.
4. **Design** (`sdd-design`) — technical approach and architecture decisions. **This is where the brief's open decisions are RESOLVED, with the user.** Reads proposal + spec (runs AFTER spec, not in parallel). Persist `sdd/<change-name>/design`. → **GATE**.
5. **Tasks** (`sdd-tasks`) — ordered, atomic checklist (include **Phase 0 of components** if there is UI). Reads spec + design. Persist `sdd/<change-name>/tasks`. → **Plan approval GATE**. Once approved, it moves to **Preview** (NOT directly to Apply). **Up to here and during Preview: ZERO code, ZERO migrations, ZERO setup.**
6. **Preview** (`mala-pata-sdd-preview`) — MANDATORY human walkthrough between tasks and apply (via Agent, same mechanism as above): translates the plan into human language and detects duplication / badly thought-out architecture / hardcoded flows. **Precondition (Hard rule #4)**: before launching preview, confirm that the WHAT is closed — no open objective red cards nor scope decisions still under debate. If the objective is still under discussion, do NOT launch preview: go back to explore/propose. Preview assumes a defined objective; it reviews the plan, not the objective. `mala-pata-sdd-preview` itself reads tasks + design (+ spec + proposal + **the real code of the worktree**) and decides in a self-assessment **how many blind reviewers to run (0, 1 or 2)** — it NO longer depends on `sdd-tasks` recommending it. It does NOT write code. Persist `sdd/<change-name>/preview`. → **MANDATORY anti-rubber-stamp GATE**: ALWAYS interactive, **immune to automatic mode** (even if they asked for "auto up to X", this phase STOPS anyway) — whether or not there is an audit. The orchestrator presents the gate that the artifact brings (directed questions + disposition per finding REUSE/REFACTOR/IGNORE when there was an audit — never a "global OK"). **Apply stays TIED to the approved dispositions.** Only with the preview approved do you move on to Apply. **Kickoff handoff to preview (and to any SDD phase that needs the DoD verbatim)**: the engram topic `sdd/<change-name>/kickoff` holds only the pointer `Kickoff in file: <path>`, not the content — so pass the kickoff's **ABSOLUTE PATH** in the phase prompt (e.g. `Kickoff: <ABS-path>`) so the phase can `Read` the file and copy the DoD verbatim.
6.5. **Worktree freshness gate** (between approved preview and apply, BEFORE writing a single line) — **auto-update-and-notify, it is NOT a human pause unless there is a real conflict**. Between when the worktree was created (Step 2) and this point all the planning went by (sometimes hours or days of gates), so the base may have advanced. Since phases 1-6 **do not write code**, the worktree's branch has no commits of its own and updating it is a **risk-free fast-forward**. ALWAYS check:
   1. `git -C <ABS-worktree> fetch origin <base>` (the `<base>` is the kickoff's `branch_base`).
   2. `git -C <ABS-worktree> rev-list --left-right --count origin/<base>...HEAD` → `A` (base ahead) `B` (worktree ahead).
   3. **A=0** → worktree up to date. Continue to apply (an optional line: "worktree up to date with `<base>`").
   4. **A>0 and B=0** (normal case — planning wrote nothing) → **automatic fast-forward**: `git -C <ABS-worktree> merge --ff-only origin/<base>`. **Warn in ONE line** ("base `<base>` advanced `A` commits; worktree updated by fast-forward") and continue to apply. You update on your own, you do not ask for OK.
   5. **A>0 and B>0** (the worktree ALREADY has commits of its own — typical when RESUMING mid-apply) → **the only situation that STOPS**: it is no longer ff, it is rebase/merge with possible conflict. Report and offer `git -C <ABS-worktree> rebase origin/<base>`; if there are conflicts, leave the worktree as is and wait for a human decision. **Never force** (`--force`, `reset --hard`, `--no-verify`).
   6. **Cross-check with migrations**: if `A>0` and this change has a migration, a sibling branch may have merged its migration in that advance → fire early the number re-verification of Step 4.1-bis (measure git). If your provisional number was taken by another branch, renumber (regenerate) **BEFORE apply**, not at merge — it is cheaper to discover it here.
   7. After the fast-forward, reconfirm the executable environment (the `.env`/`node_modules` symlinks survive an ff, but verify they are still resolved) before starting apply.
7. **Apply** (`sdd-apply`) — only now is code written. **Execution strategy**: apply the kickoff's `execution_strategy` when ordering the tasks and **forward it to the `sdd-apply` delegation**, exactly as `tdd_mode` is forwarded. `none` → no change. Anything else → follow `_shared/mala-pata-execution-strategies.md` verbatim (including its mandatory wiring guardrail); do not restate it. **Bug entry check**: when the kickoff's `kind: bug`, apply `_shared/mala-pata-bug-entry-check.md` before the first code write and carry it into the `sdd-apply` delegation; `kind` never changes the lane. For each task: **STRICT TDD** (Red → Green → Refactor) + **100% verify** (0 warnings/critical). Migration with the kickoff's **provisional** number (it is NOT yet final — it is confirmed or renumbered at merge, see Step 4.1-bis), validated **according to the project's testing convention** (round-trip if applicable). Persist `apply-progress` (MERGE, not overwrite). **Each work-unit/batch closes with ≥1 work-unit commit on the feature branch** (Conventional Commit, tests + docs alongside the behavior). **RDD per commit (user's switch, same as the organic lane):** after each work-unit commit, if RDD is on, run — in THIS root session, not inside the apply sub-agent — `gentle-ai review assess --cwd <ABS-worktree> --agent claude-code --base-ref <last reviewed boundary> --committed-only --json`, read `review_due`, and if true run verbatim the `next_transition.command` it returns (the boundary advances on acknowledgement). The scoped `--base-ref` is mandatory (first boundary = the branch point off `base`/umbrella, NEVER main) — apply `_shared/mala-pata-rdd-base-ref.md`. The full RDD detail (tiers, medium/high consent, continuations) lives in the CLAUDE.md ODD protocol — do not reimplement it. On closing each batch/phase → summary + PAUSE.
   - Phase 0 (if there is UI) — **MANDATORY Storybook-first + Atomic Design + reuse-first** (recurring error: things get created without this):
     - **BEFORE building, audit the project's library/workshop and list REUSES / ADAPTS / NEW per component** — reuse or compose on top of what exists, only create what does not exist.
     - Build with **Atomic Design**: **atom → molecule → organism**, in that order; no monolithic organisms. One story per component with its states/variants.
     - **HARD RULE — NEVER write PRESENTATION specs before visual approval.** Apply's **STRICT TDD does NOT apply** to the visual Phase 0. (Recurring real error: dozens of green specs were written on a layout that the human later rejected — work thrown in the trash and, worse, the "green" TDD gave a false sense of progress.) Split the specs into two categories:
       - **BEHAVIOR** (which service/channel is called and with what arguments, validations, transaction sequence, permissions, model state) → **yes**, it goes with TDD before the visual approval; it **survives** any redesign.
       - **PRESENTATION** (structural `data-testid`, number/order of sections, CSS classes, viewport measurements, presence/absence of blocks in the DOM) → **FORBIDDEN to write them before the visual OK**; they die with the layout. They are written **after**, against the already-approved design.
       - Category test, when in doubt: *is this assertion still true if the human picks another layout?* If the answer is no → it is presentation → it goes after.
     - The visual Phase 0 is built with **stories + fixtures ONLY** (zero layout specs) — as cheap as possible to throw in the trash, because that is what the gate is for.
     - Corollary for **Spec/Design**: presentational success criteria (measurements, `data-testid`, section count) stay marked as **provisional** until the visual gate passes; do not turn them into TDD invariants before that OK.
     - **Do not offer layout variants that are the same box with the content reordered.** If the alternatives share the same inner component without redesigning, they are not design alternatives: they are the same screen. Commit to ONE direction and show it.
     - Wait for **APPROVAL** before continuing; once approved, the rest advances without further component approvals.
8. **Verify** (`sdd-verify`) — final verification vs spec/tasks + **Definition of Done** checklist. It must pass at **100%**. Persist `sdd/<change-name>/verify-report`. → **GATE**.
9. **Archive** (`sdd-archive`) — only with verify green: sync delta specs → main specs, close the change. Persist `sdd/<change-name>/archive-report`.

> If at any point an unresolved decision appears, **raise it to the Design phase and consult** — do not resolve it by coding.

## Step 4 — Closing: PR, pipeline/CI review and cleanup (post-cycle, one sub-phase at a time, same GATE rigor as Step 3 — never sit passively waiting for the human to ask you, you check and announce)

### 4.1 — Closing report
After Verify (100%) + Archive, report status — **Done** (evidence: TDD green, verify 100%) or **partial** (what is missing and why). `verify-report` is already in engram. It is only a summary — you go straight on to 4.2, without waiting for OK here.

### 4.1-bis — Migrations: re-verify and renumber before integrating (only if the change touched migrations)
If this change created a migration, its number was **provisional** (see Step 3 phase 7 and the kickoff). **Right before integrating** — not when opening the PR, but as close as possible to the real merge (the project rule "the first to merge keeps it") — re-measure git:
1. List the numbers occupied in the base branch AND in the sibling in-flight branches (with the project's command — e.g. `git ls-tree -r --name-only <branch> -- <migrations-folder>`). **Do NOT count files on disk.**
2. **If your provisional number is still free** → confirm it and continue to 4.2.
3. **If a sibling already took it (merged first)** → **renumber to the next free one**. The HOW belongs to the stack (`sdd-init` knows it): with a chained-state migrator (journal/snapshots, e.g. drizzle-kit) it is **NOT renaming files — it is regenerating** (delete the migration + its snapshot, revert the journal entry, `git pull` of the base with the winner, regenerate against the schema, re-write the paired rollback) and **re-run the round-trip**. Only with the final number and the round-trip green do you continue to 4.2.
4. If the PR stays open waiting for human merge and in the meantime a sibling merges → **repeat this check before the final merge**. Leave it noted in the PR body.
Do not continue to 4.2 without the migration number confirmed (or renumbered + round-trip green).

### 4.1-ter — Smoke test with seeded data → MANDATORY GATE (only if applicable)
A quick manual test that the REAL functionality is met, with data already seeded — so the human does not have to build the fixture by hand. It is the HUMAN acceptance gate that is missing between the machine test (verify) and the PR. It runs between 4.1-bis and 4.2.

> **Canonical test-DB guard — single source of truth.** Apply `_shared/mala-pata-test-db-guard.md` verbatim; it supersedes any restatement in this skill. Do not paraphrase or re-derive it.

1. **Applicability gate — you propose, the human confirms (one line).** Derive the proposal from the shape of the change and from the kickoff's `smoke_test` field:
   - **It is SKIPPED** (propose "no"): pure refactor, config, docs, chore, internal util with no surface that a human exercises, **purely visual/presentational changes** (layout, colors, hover, spacing — the visual approval already covers them), or when verify already covers the end-to-end case with data. A MIXED change (visual + behavior) is not skipped because of the visual part: the behavior part weighs.
   - **It runs** (propose "yes"): the change adds/alters behavior that a human would exercise by running the app and that verify does not test end-to-end with real data.
   - If the kickoff brings `smoke_test.needed: yes|no`, respect it; with `auto`, propose and wait for the OK in one line. If "no" → record it and continue to 4.2.

2. **DB fork — MANDATORY before any seed/run; NEVER smoke against the shared base test DB.** The smoke runs against an **ephemeral FORK of the test DB**, created fresh for this run — not the shared/base test DB. Running the smoke against the base is exactly what this gate forbids: it pollutes the shared DB and couples parallel sessions (it was happening). Create the fork with the **project's DB-fork mechanism** (what `sdd-init` detected, or confirm with the human if it is not recorded) — a provider DB branch, a `createdb --template <test-db>` copy, a throwaway schema, or a disposable container DB, whatever the stack offers. Point the **app/server, the seed, and the walkthrough** all at the **fork's** connection string (not the base). **If the project has NO fork mechanism → STOP and tell the human** (which mechanism to add, or explicit permission for another isolation) — do NOT silently fall back to the shared base DB. The fork is **ephemeral**: it is always dropped in cleanup (4.5).

3. **Script + seed recipe — orchestrate `mala-pata-walkthrough` (QA/UAT lane).** Do not write your own script: ask `mala-pata-walkthrough` for this change's walkthrough. It ALWAYS returns the **access block** (test URL + credentials + server running **against the fork from step 2**), the fixed **table** `# | Given (path) | When | Then`, and —if it touches DB— the **`## Seed`** section (fixture recipe derived from the `Given`s + the kickoff's `smoke_test.data`). It runs BEFORE the seeding, because the seed reads that recipe.

4. **Seed (only if it touches DB) — delegate to `mala-pata-seed`.** The seeding is executed by `mala-pata-seed`, which reads the `## Seed` section of the walkthrough's QA and seeds with the project's mechanism (`sdd-init`), **idempotently**, **into the fork from step 2** (never the shared base, never prod). A single executor for in-cycle (here) and standalone. Present to the human what was seeded (ids/records) together with the script. If the change does not touch DB (UI-only with no data), skip the seed.

5. **Run it — delegate to `/mala-pata-walkthrough-start` (who runs it = by delicacy).** Do NOT improvise the browser run: hand the walkthrough to `/mala-pata-walkthrough-start`, which reads the QA's `smoke_delicacy` and either runs it itself (**low** → on its own, leaves evidence, no question; **medium** → runs it + flags "review the evidence") or, for **high/delicate** (money, prod-like data, irreversible, judgment), prepares it and hands YOU the step list to run by hand. Evidence — one screenshot + a Playwright trace per phase — lands in the in-repo evidence folder (never a temp dir). **Report that folder to the human by its ABSOLUTE worktree path — ALWAYS, regardless of how the smoke was produced** (a browser walkthrough via `/mala-pata-walkthrough-start`, or any other smoke shape such as a direct artifact render where no browser runs): resolve `<ABS-worktree>` with `git rev-parse --show-toplevel`, then `<ABS-evidence>` = `<ABS-worktree>/mala-pata/walkthroughs/<slug>/evidence/`, and give the copy-paste `<opener> <ABS-evidence>` line (platform primitive from `_shared/mala-pata-platform.md`, emitted resolved: `open` on macOS, `xdg-open` on Linux). NEVER report the repo-relative path — the run happens in an isolated worktree, so a relative path forces the human to hunt for the folder (same rule as `/mala-pata-walkthrough-start` Hard rule #4). The verdict is by assertions + the console/network gate, not by eyeballing a screenshot. If Playwright MCP is unavailable it falls back to the by-hand path (treated like high). This is the executor twin of the seed in point 4. **Finally, persist that evidence OUT of the ephemeral worktree per `_shared/mala-pata-evidence-persist.md`** — MOVE `<ABS-evidence>` to the durable `<ABS-repo>/mala-pata/walkthroughs/<slug>/evidence/` (the main repo, which the 4.5 cleanup's `git worktree remove` never touches) so the trace + screenshots survive; from here on report and record THAT durable path (final-table `Evidence persisted` row, phase-status marker `evidence` field). A `delicacy: high` hand-off or a smoke that produced no evidence has nothing to move (no-op).

6. **Confirmation → hard GATE.** Ask explicitly: **"Was the functionality met? (yes / no)"** (with the evidence from point 5 in hand).
   - **Yes** → record it and continue to 4.2.
   - **No** → do NOT open the PR: **reopen tasks** with what failed (it goes back to the cycle: apply, or design if it is a deep issue), just like any finding that reopens TODOs.

7. **Teardown — the fork is ALWAYS dropped.** The ephemeral fork from step 2 is torn down at cleanup (4.5) regardless of the gate's outcome — it existed only for this run, so there is no "keep the seeded data" question: the shared base was never touched, nothing on it needs cleaning. Drop the fork with the same project mechanism that created it; if the drop fails, report it — never leave an orphaned fork silently.

Do not continue to 4.2 without: (a) the "not applicable" confirmed by the human, or (b) the human's confirmation that the functionality was met.

### 4.2 — Destination of the work → **MANDATORY GATE**
As soon as Verify is green, **STOP and ask yourself, without the human having to ask you** — **NEVER assume a PR** nor carry on past it:
> How do I close this: **(a) open a PR** (towards which branch — `main` or another?), **(b) merge into a feature branch** (which one, e.g. `feature/<name>`), or **(c) fast-forward into an umbrella** (only when the kickoff's `delivery_mode` is `ff-umbrella`)?
- **(a) PR**: check whether there is **already an active PR** for this work (`gh pr list` / `gh pr view`). If it exists → **consolidate there**, do not open a second one (a single active PR). If not → propose and **open the PR only with OK** (title, summary, link to SDD artifacts in engram). **Do not merge/close the PR without an explicit request** — you stop at **green CI**. (The branch is NOT touched at this point: it is only deleted in the cleanup and ONLY once merged — see 4.5.)
- **(b) Merge into a feature branch**: integrate the SDD's branch into the indicated feature branch **only with the user's OK**. Commits with **explicit pathspec**. (Once the merge is done, the SDD's branch is integrated → it is deleted in the cleanup, 4.5.)
- **(c) Fast-forward into an umbrella** (only when the kickoff's `delivery_mode` is `ff-umbrella`): the target umbrella MUST match `umbrella/*` — **FF is NEVER allowed to `main`/`development`** (if the target is not `umbrella/*`, refuse and fall back to a PR). With the user's OK, fast-forward the umbrella to the feature tip: `git -C <ABS-repo> fetch`, then the **`--ff-only`** merge of the feature into the umbrella — **never a merge commit, never `--force`**. If it is NOT a clean fast-forward (the umbrella diverged) → **STOP and report**; do not silently fall back to a non-ff merge. Once the umbrella advanced, the feature branch is integrated → deleted in cleanup (4.5).
- **Trailers on the landing commit (both a and b):** the commit that lands this change on integration carries these git trailers (each on its OWN line): `Mala-Pata-Phase: <change-name>`, `Mala-Pata-Domain: <domain>`, `Mala-Pata-Roadmap: <slug | none>`, `Mala-Pata-Lane: loop` (domain + roadmap from the kickoff frontmatter) — for a merge-to-feature (b) put them in the merge commit; for a PR (a) include them in the squash-commit message so they reach git history. `mala-pata-roadmap-radar` matches by phase, `mala-pata-domain-radar` by domain, since the branch is deleted in cleanup (4.5).

  > **Canonical commit-trailer schema — single source of truth.** Apply `_shared/mala-pata-git-truth.md` verbatim; it supersedes any restatement in this skill. Do not paraphrase or re-derive it.
- In both cases: if there are conflicts or red CI → **STOP and report**, do not force.
Do not continue to the closing without the human's explicit answer to this question.

### 4.3 — (RDD is per-commit in apply, not a close gate)
**RDD runs per work-unit commit DURING apply** (Step 3 phase 7), under the user's switch — the same per-commit code review as the organic lane. Now that mala-pata OWNS the SDD lane, the old "RDD belongs only to ODD" rule is gone (it was a gentle-era coupling, not a principle). RDD is NOT a close gate: by the time you reach the close, each work-unit commit was already assessed. So from **4.2** (destination + human's OK) you go straight to **4.4** (CI); there is no separate receipt gate at close. Preview (plan-level, pre-apply) and RDD (code-level, per-commit) are complementary, not redundant.

### 4.4 — Pipeline/CI review → your PROACTIVE check, not passive
After opening the PR (or merging), **you yourself actively review the run's status** — do not wait for the human to ask you "and the CI?" nor assume it turned out green. Use the project's tool (GitHub Actions → `gh run list`/`gh run view`; Azure DevOps → `az pipelines runs list`/`az pipelines runs show`; GitLab → its CLI/API; Jenkins/others → whatever applies). Confirm that **ALL stages** of the relevant run are green before announcing anything.
- If something is **red** → **STOP**, bring the log of the step that failed and report the **exact error**. Do not mark "Done" with the pipeline red.
- If the change includes **migrations/DDL**: explicitly verify that the deploy's `migrate`-equivalent step passed (it is usually the one that breaks the most). If it fails, report the specific reason (graph conflict, data-migration, etc.).
- Distinguish an **infra** failure (transient/retryable) from a failure **of the change** (it has to be fixed before closing).
- If the project does NOT have CI/pipeline → leave it explicit and continue (do not invent one).
Do not continue to 4.5 without confirming yourself that the relevant pipeline is green (or that there is no pipeline).

### 4.5 — Cleanup → **MANDATORY GATE, your PROACTIVE check — never wait for them to ask**
As soon as 4.4 closes green, **check the status yourself** (`gh pr view` of the PR, or `git log` of the feature branch) — the trigger is that 4.4 came out green, **NOT** that the user tells you or reminds you. As soon as you confirm PR closed/merged (or merge into the feature done) **announce explicitly**:
> "PR/merge closed and CI green. Ready to do the cleanup (kill processes, delete worktree, delete local+remote branch). Shall I proceed?"

Only with the human's OK (or if the profile is running in explicit automatic mode requested by the human — never by default), **from outside the worktree** (main repo/orchestrator — you cannot remove the worktree where you are standing):
- **Kill background processes/servers** that you left for this SDD (dev server, test/vitest watch, etc.).
- **Evidence safety (before removing the worktree):** confirm the smoke evidence was already moved to the durable main-repo path at 4.1-ter (`_shared/mala-pata-evidence-persist.md`). If a worktree still holds un-moved evidence, move it FIRST — never run `git worktree remove` with walkthrough evidence still inside the worktree.
- `git worktree remove <ABS-worktree>` + `git worktree prune` (the `.env`/`node_modules` symlinks go away with the folder — it **does not touch** the main repo's target).
- Delete temporary files / build artifacts that were left over.
- **Delete the merged branch — local AND remote — as a STANDARD part of the cleanup** (an already-integrated branch is dead code; it needs no separate request beyond the OK above). Local: `git branch -d <branch>` (use `-d`, not `-D`: `-d` fails if it is NOT merged, protecting you). Remote: `git push origin --delete <branch>` (or `az repos ref delete` / the project's equivalent). **Exception — do NOT delete the branch if the integration did NOT happen**: PR just opened without merge, abandoned PR, or a merge that did not reach green. In those cases the branch has unintegrated work → ask for explicit separate OK before deleting. (If when merging the PR you already used `--delete-source-branch`, the remote no longer exists — you only clean the local one.)
- **Drop the smoke's ephemeral DB fork — ALL its DB side-effects die with it.** The smoke ran against an **ephemeral fork of the test DB** (4.1-ter step 2), so every DB side-effect of this run — the seeded recipe data AND the walkthrough byproducts (records created while clicking through the app) — lives **inside that fork**. Drop the fork with the project's mechanism (the one that created it); that single drop cleans everything this run touched. **NEVER wipe the shared base/test DB** — the smoke never touched it (that is the whole point of the fork). If dropping the fork fails, report it; never leave an orphaned fork silently. (Standalone `/mala-pata-seed` outside a cycle keeps its own test-DB-persistence choice; this is about the in-cycle smoke fork only.)
- Confirm that nothing was left running or hanging.

## Step 5 — Final summary as a TABLE (MANDATORY)

When EVERYTHING is finished (verify + archive + PR/merge + CI + cleanup), **ALWAYS close with a status table** — not loose prose. **BLUF first** — one `Result:` line above the table: `Result: ✓ complete · <n>/<n> milestones` (or `◐ partial` / `✗ blocked` with the reason).

**Timing line** (below Result): `Cycle: started <ISO> · ended <ISO> · <duration>`. Record `cycle_started_at` back at Step 2 (worktree ready) and `cycle_ended_at` now, and **stamp both on the kickoff frontmatter** (`mala-pata/kickoffs/<change-name>.md`) so the loop's created→ended is persisted (the kickoff's `created_at` = when it was planned). Wall-clock — it includes human-gate and CI waits, not compute time. Fill every generated timestamp from the machine's local clock — run `date '+%Y-%m-%dT%H:%M:%S%z'` and use its exact output (local time with UTC offset, e.g. `2026-11-01T17:25:40-0500`); never invent the time and never default to UTC. Then the table: 3 columns (`Milestone | Status | Evidence`), Status uses the shared workflow lexicon glyph + word (`✓ done` / `◐ partial: <reason>` / `○ pending` / `✗ blocked: <reason>` / `∅ n/a`), specifics in the **Evidence** column — never a bare "ok". Same shape as `/mala-pata-organic-start` Step 8.

Canonical rows (include ONLY those that apply; do NOT invent a row that did not happen):

| Milestone | Status | Evidence |
|---|---|---|
| Worktree + base | ✓ done | `<branch>` off `<base>` |
| Explore | ✓ done | `<n>` files/seams mapped |
| Propose | ✓ done | proposal persisted |
| Spec | ✓ done | `<n>` requirements |
| Design | ✓ done | approach chosen |
| Tasks | ✓ done | `<n>` tasks |
| Preview gate | ✓ done | approved (1-line comprehension autotest) |
| Apply (TDD) | ✓ done | Red-Green-Refactor, `<n>` tests |
| Verify | ✓ done | PASS `<n>/<n>`, `0 CRITICAL` |
| Review per candidate (if RDD on) | ✓ done / ∅ n/a | `<acknowledged / n-a>` |
| Migrations (if any) | ✓ done / ∅ n/a | final `<N>` (first-to-merge) |
| Smoke test (fixtures + human confirmation) | ✓ done / ∅ n/a | functionality OK · evidence → `<ABS-evidence>` (absolute), or did not apply |
| Evidence persisted | ✓ done / ∅ n/a | moved to durable `<ABS-repo>/mala-pata/walkthroughs/<slug>/evidence/` (survives cleanup), or no evidence to move |
| e2e real case `<id>` | ✓ done | `<obtained>` vs `<expected>` (delta `<%>`) |
| No-regression | ✓ done | `<Nf>/<Ne>` identical to baseline |
| PR `#<n>` → `<branch>` | ✓ done | MERGED (merge commit `<sha>`) |
| CI post-merge | ✓ done | GREEN (`<build detail>`) |
| Archive | ✓ done | delta specs merged, change archived |
| Cleanup (worktree + local/remote branch) | ✓ done | branch + worktree removed |

(LITE/MINIMAL merge Spec+Design into one `Spec+Design` row; include ONLY the rows that actually happened.)

> **Canonical structural-labels rule — single source of truth.** Apply `_shared/mala-pata-structural-labels.md` verbatim; it supersedes any restatement in this skill. Do not paraphrase or re-derive it.
**Frozen close labels** — columns `Milestone` · `Status` · `Evidence`; BLUF label `Result:`; the Milestone column is exactly the canonical row set above (`Worktree + base` · `Explore` · `Propose` · `Spec` · `Design` · `Tasks` · `Preview gate` · `Apply (TDD)` · `Verify` · `Review per candidate (if RDD on)` · `Migrations (if any)` · `Smoke test (fixtures + human confirmation)` · `Evidence persisted` · `e2e real case <id>` · `No-regression` · `PR #<n> → <branch>` · `CI post-merge` · `Archive` · `Cleanup (worktree + local/remote branch)`; LITE/MINIMAL `Spec+Design`); Status tokens `✓ done` · `◐ partial: <reason>` · `○ pending` · `✗ blocked: <reason>` · `✗ red: <reason>` · `∅ n/a`.

**Structure:** Definition of Done + information radiator (Cockburn).

Table rules:
- **Omit rows that do not apply; never rename or translate a row label** (only the Evidence value is free): no migration → remove the `migrate <N>` from the CI row's Evidence; no real e2e case → omit that row; PR vs merge-to-feature → keep the `PR #<n> → <branch>` row and put the destination in its Value; project without CI → keep the `CI post-merge` row with Status `○ N/A (project without pipeline)` as a Value, not a new label.
- **No false green**: if something was left partial/red/pending, the row carries the specific reason, prefixed `◐ partial: <reason>` or `✗ red: <reason>` — the table must reflect the truth of the closing (consistent with the rule of not marking "Done" with a red pipeline).
- **Emit this block's structural labels verbatim in English** — the enumerated set above is frozen: section headers, the Milestone-column labels, table/column headers, and enum/option tokens stay English even when the conversation is in the user's language; only the values and content are localized.
- Below the table you can add 1-3 lines of non-blocking follow-ups if there are any; the rest of the detail already lives in the engram artifacts.
