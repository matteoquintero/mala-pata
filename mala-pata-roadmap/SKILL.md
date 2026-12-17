---
name: mala-pata-roadmap
cognitive_tier: heavy
model_pin: fable   # per-phase pin over the tier (model-policy.md) — deepest reasoning; xhigh on Codex
description: >
  Planning layer ABOVE the lanes (organic/loop), routed by /mala-pata-triage.
  Receives ONE large objective, analyzes it, researches how it is solved (web + how the big players
  do it), reads the project's .codegraph/ to anchor it to the real code, asks questions if context
  is missing, and breaks it down into a DAG of unit-sized phases (each phase = a shippable vertical
  slice that fits in ONE unit: one organic or one loop). Each phase gets a TENTATIVE ROUTE
  (organic, loop:PROFILE or shot) as an approximation — but triage is the one that decides on arrival,
  with the information already updated by the previous phases. Writes a versionable roadmap .md in
  the repo. It does NOT execute, does NOT run any lane, does NOT touch code: it only produces the
  phase map that you then pass one by one to /mala-pata-triage.
  Trigger — "roadmap de <objetivo>", "descomponé este objetivo grande", "armá el plan de fases",
  or any objective too large for a single unit.
license: Apache-2.0
metadata:
  author: matteoquintero
  version: "2.26.0"
---

# /mala-pata-roadmap — large objective → DAG of unit-sized phases (organic or loop)

User objective: **input delivered by the CLI**

Your job: turn a LARGE objective into a **DAG of phases**, where each phase is so small that it
fits in **ONE unit** — one `/mala-pata-organic` or one `/mala-pata-loop`. You assign each phase a
**tentative route** (organic, loop or shot) as an approximation. You produce a `.md` with that roadmap and **nothing
else** — you do not write code, you do not run any lane, you do not apply. Afterwards the human takes each phase and
passes it to `/mala-pata-triage`, which decides the final lane with the information of the moment.

> **Hard rule #1 — you execute NOTHING.** Not code, not migrations, you do not run `/mala-pata-triage`,
> `/mala-pata-loop` or `/mala-pata-organic`. Your only deliverable is the roadmap `.md` (+ a pointer in
> engram). The DAG is a plan, not an order to implement.
>
> **Hard rule #2 — ENTRY GATE: earn the roadmap before building one; never inherit "multi-unit".** On
> invocation, FIRST investigate the real code (Step 2) and derive the gap (Step 4-ter). **"Multi-unit" is a
> CONCLUSION of that investigation — never inherited from research's `size_signal` nor from the human asking
> for a roadmap.** If the investigated gap fits in ONE unit (one organic/loop, or a shot), **STOP, say in one
> line WHY it collapsed (what the code already solves), and bounce to `/mala-pata-triage`** — do NOT present
> or write a DAG. This skill is only for objectives whose gap genuinely needs decomposition. Over-decomposing
> something small — or drawing a speculative DAG on an unverified premise — is the anti-pattern this skill exists to avoid.
>
> **Hard rule #3 — the route per phase is a FORECAST, not a commitment.** You classify each phase
> as organic or loop with your best reading of TODAY, but **triage re-decides on arrival** (see Step 4-bis):
> previous phases resolve unknowns, so a phase forecast as loop may become organic
> (or the other way around). You forecast; triage rules.

> **Canonical standard-grounding rule (advisory).** Apply `_shared/mala-pata-standard-grounding.md` where applicable: prefer the project's `approved` captured standard when producing a DoD, kickoff, implementation or QA scenario (resolve via the two-level `mala-pata/standards/` structure, flat fallback; `approved` only). A nudge, not a gate; a NEW convention still goes through `/mala-pata-triage`'s new-standard permission; proceed best-effort if none covers it.

## Requirements (orchestrate, don't reinvent)

mala-pata orchestrates community tools — it does not reimplement them. Check at startup:

- **Required**: none.
- **Recommended** (with fallback — if missing, warn in one line and continue degraded):
  - `codegraph` — code graph (anchoring and structure). Fallback: grep. Install: global npm CLI; per-project init with `gentle-ai codegraph init --cwd <repo>`.
  - `serena` — symbol-level navigation and editing. Fallback: codegraph/grep. Install: `uv tool install -p 3.13 serena-agent && serena setup claude-code`.
  - `WebSearch/WebFetch` — external research. Fallback: disclose that there is no external research. Install: not required (native client tools).

Check: `command -v <tool>` (CLI) or `claude mcp list` (MCP, e.g. serena). If a required one is missing, do not continue.

## Step 0 — Does it merit a roadmap? (size + vagueness gate)

> **Canonical lane-routing gate — single source of truth.** Apply `_shared/mala-pata-lane-gate.md` verbatim; it supersedes any restatement in this skill. Do not paraphrase or re-derive it.

- **Research doc first**: if the input is a slug (or path) that resolves to an existing `mala-pata/research/<slug>.md`, `Read` it and use its Define fields and findings as the objective's starting context instead of only the raw text. When the research carries **several DoDs (one per requested rule)**, treat each independent DoD as a **candidate phase** (one DoD → one shippable vertical slice) — but still verify each against the code (Hard rule #2, Step 4-ter): a DoD the code already satisfies is dropped (not made a phase), and if the whole set collapses to one unit, bounce to `/mala-pata-triage`.

- **Is it big enough?** If the objective fits in ONE unit (one organic or one loop) → Hard rule
  #2 (redirect to `/mala-pata-triage`).
- **Is it clear enough to decompose?** You need to infer **what** is to be achieved, **for
  whom/where** (module/domain) and **what success looks like**. If the object itself is missing ("improve the
  app") → ask for the minimum and wait; do not invent scope.
- Recoverable (1-2 pieces of data missing) → ask concrete questions and wait. This is the question gate.

## Step 1 — Define the DESIRED STATE: the dimensions of the complete objective

The roadmap's goal is NOT to cover what the human LISTED — it is to cover what the objective NEEDS.
The request almost always ends up incomplete; your job is to close the gap. **Bias: better too much,
than too little.** There are two symmetric errors to avoid:

**Shrinking to what is easy to measure** — anchoring on the first inventory the code lets you grep
(a metric, a report) and planning only that facet.
**Covering only what the human said** — the request is incomplete by default; if you do not look for what
is missing, the human ends up discovering it in production.

> **Canonical objective-completeness rule — single source of truth.** Apply `_shared/mala-pata-objective-completeness.md` verbatim (dimension sweep, fork test, Level 1/2 proportionality); it supersedes any restatement in this skill. Do not paraphrase or re-derive it. The three sources and MECE check below are how the roadmap APPLIES it at full breadth.

Define the **desired state** (the COMPLETE objective) by joining THREE sources:

1. **What the human said** — re-read the literal objective, list each facet. What "types of thing"
   does it span? What does "all / any / complete" imply?
2. **What the DOMAIN needs** (external research, Step 2.3) — the **canonical feature-set** of
   how mature teams solve this kind of objective. It is the anti-forgetting net (domain checklist,
   ISO/IEC 25010 style for software). In **two levels** (see Step 4-ter): *adjacent-implied* (what
   completes or directly implies what was asked) vs *broad domain* (the rest of the domain's universe).
3. **What the repo's intent docs ALREADY anticipate** — read the architecture/intent documentation
   that exists, **wherever it is** (`CLAUDE.md`, `ARCHITECTURE.md`, READMEs, RFCs, design notes). Do NOT
   assume a fixed folder; if the repo has documented pending items, they are often gaps the human forgot.

Also express the objective as **jobs-to-be-done** ("as <user>, I need <job> in order to <benefit>"):
it catches user-facing gaps that the feature list does not show (e.g. a screen that is needed and
nobody named).

**MECE check + 100% rule**: the set of dimensions must be *mutually exclusive* (no overlap) and
*collectively exhaustive* (covers the WHOLE objective, no gaps). If it is not exhaustive, dimensions are
missing — keep looking. This is the check that forces completeness.

This list of dimensions is the **coverage contract** against which the DAG is measured (Step 5). If the
objective turns out to be enormous, do NOT assume it all goes in one roadmap: at the gate (Step 5) you offer scope. You
do not narrow it silently.

## Step 2 — Inventory EACH dimension + research + anchor to the real code

In parallel, without writing anything. **Inventory ALL the dimensions of Step 1, not just the easy one:**

1. **Active project**: detect the repo/cwd and read its architecture (`CLAUDE.md`, `ARCHITECTURE.md`,
   or equivalents). `mem_search` for related prior work.
2. **.codegraph/ + per-dimension inventory**: if the project has an index, use `codegraph_explore`
   (or CodeGraph's read-only commands) to map modules, symbols and dependencies. Run an
   inventory for EACH dimension of Step 1 (what already exists, what is raw, how much), not just for the
   one you grep in a single command. If a dimension cannot be measured by code (e.g. an inventory of a
   kind of artifact that has no unique marker), say so explicitly and estimate — do not delete it from the map.
   If there is no `.codegraph/`, map with Read/Grep/Glob the minimum needed to understand the real seams.
3. **External research** (WebSearch/WebFetch): the domain's **canonical feature-set** — how
   mature teams solve it, what known patterns/mistakes exist. Separate it into **two levels**:
   *adjacent-implied* (completes/implies what was asked) and *broad domain* (the rest). **Anchor what you bring
   to YOUR code** — a best practice that ignores what already exists is useless (reuse-first, same as preview).
4. **Questions**: if after this there remain open decisions that change the shape of the DAG —
   including any dimension you could not inventory well — ask BEFORE decomposing
   (do not resolve it by guessing). Include here the **product/scale decisions** (who uses it, at
   what scale, which model) that reshape the DAG: ask them yourself, proactively, do not wait for
   the human to offer them — a single one of those can collapse half a roadmap.

## Step 3 — Architecture pass BEFORE decomposing

Before cutting into phases, define the **real seams** along which the work will split
(interfaces, modules, data boundaries), anchored to the `.codegraph/` of Step 2. This is what makes
the phases come out along clean edges and not along arbitrary themes — the lesson from planners that
decompose without an architecture view and end up with phases that are not shippable on their own.

## Step 4 — Decompose into a DAG of phases

Produce the phase graph with these rules (all of them, none optional):

- **The DAG must COVER all the dimensions of Step 1**, not just the easiest one to measure. Each
  dimension appears covered by at least one phase, or is explicitly marked as deferred / out of scope
  (for the Step 5 gate). Never leave a dimension out without naming it.

- **Each phase is a shippable VERTICAL slice** — an end-to-end slice that leaves the system
  working, not a horizontal layer ("the whole DB", "the whole UI"). If the phase cannot be merged
  and stay green on its own, it is not a valid phase.
- **Each phase receives a TENTATIVE ROUTE, with the triage border** (triage's gate):
  - Can the phase's **What + Done + Decisions** be stated, given what its dependencies will already
    have resolved by the time its turn comes? → tentative **organic** (or **shot** if it is also trivial:
    1-3 files, no migration/contract/new UI).
  - Is a decision still open? **Distinguish before marking loop** (not "there is a decision → loop"):
    - **Decidable with a question** (known options, the human chooses) → NOT loop: tentative
      **organic**, and note the question triage will ask on arrival to close it.
    - **Needs design** (a SCOPED design choice per the lane-gate: boundaries known, viable designs
      with tradeoffs) → tentative **loop:PROFILE** (FULL/STANDARD/LITE/MINIMAL).
    - **Approach unknown** (broad; a probe is needed before options or boundaries can be listed —
      per the lane-gate's ordered test) → NOT loop: the phase is SPLIT into
      `spike → implementation phase(s)` (see "Spike phases" below).
  - For each loop phase, note **which design decision** makes it loop — it is what triage re-checks
    on arrival (if it is already resolved, the phase becomes organic).
- **Split only when the cut PAYS OFF — default to fewer, bigger phases.** The number to minimize is
  the **LOOP count, not the phase count** (`loop` is the heaviest lane: full SDD + design ceremony).
  So default to the fewest phases that each still fit in ONE unit, and split a phase ONLY when the cut
  earns one of these three payoffs:
    1. **It converts a loop into organic/shot** — carve out the piece that holds the open design
       decision so it is the ONLY loop, and the rest drop to the cheaper lanes. This is the biggest
       payoff; it is why the lane preference is **shot > organic > loop**.
    2. **It unlocks parallelism** — two independent slices that can then run at the same time.
    3. **It isolates a risky or irreversible piece** (migration, fiscal/contract, security) so that
       piece ships and is verified on its own.
  A cut that earns NONE of the three does not justify a new phase — that is over-decomposition. Mark a
  phase `loop` ONLY when its design decision is genuinely open AND cannot be carved into a smaller loop
  with the rest downgraded; when a phase looks like a loop, first try payoff #1 (split the
  design-decision into the smallest possible loop, or close it with the one triage question → organic).
  Count the loops and justify each — a roadmap that is mostly loops is a smell.
- **The hard CEILING of size is "fits in ONE unit".** A `loop:FULL` is the ceiling of a
  loop phase; an organic phase fits if the change is already specifiable. **If a phase would be larger
  than a FULL → it is SPLIT.** No exception.
- **The split trigger is COMPLEXITY / CONTEXT ISOLATION, not lines.** The "does it fit in a unit?"
  test is: does this phase's context isolate cleanly from the rest? If to understand
  or do the phase you need to load the context of half of another phase, it is still too big.
- **Each node carries an EXPLICIT IN / OUT border** — what goes in and what stays out — so that two
  phases do not step on each other or duplicate work.
- **Dependencies as a DAG**: each phase declares which other phases it depends on. The graph has no cycles.
  Give the suggested topological order (what can be done in parallel, what is sequential).
- **Tie-breaker + fragmentation floor.** When you hesitate between fewer big phases and more small ones,
  decide by the payoffs above: prefer the finer split ONLY if it removes a loop or unlocks parallelism —
  never to raise the phase count for its own sake. The floor that stops fragmentation is the **vertical
  slice**: every phase must be a shippable, independently testable slice that fits in ONE unit and
  isolates its context (the IN/OUT and ceiling rules above). A cut that produces something that cannot
  ship or be verified on its own is too fine — reject it no matter how it affects the loop count.

### Spike phases and tracer bullets

- **A phase's `Kind` is ANY of the 5 deliverable kinds** (`_shared/mala-pata-phase-kind.md`): `code` (default) · `doc` · `research` · `spike` · `ops`. A roadmap MAY be 100% NON-code (e.g. a research/doc roadmap — Mala Pata's finality is not only code); each phase routes to its kind's executor (`_shared/mala-pata-deliverable-kind-executors.md`), not necessarily a code lane. Non-`code` phases are proven by their provenance (`[file]` / `[finding]` / `[attested]`), never git.
- **`Kind: spike`** is a phase type alongside the other kinds, with tentative route `spike`. It runs as `/mala-pata-research --spike "<question>"` (read-only, scope-boxed by an exit criterion), produces a finding, and **blocks its dependents**: the implementation phase(s) it unlocks list it in `Depends on`. A spike phase is not a lane that ships; its re-entry is `/mala-pata-triage` on the finding.
- **A phase whose APPROACH is unknown is SPLIT into `spike → implementation phase(s)`** instead of being forced to `loop`. The loop-count minimization rule above keeps working (the spike is not a loop).
- **If the broad unknown affects the WHOLE objective** (not one phase), do NOT write a DAG on an unknown approach: **bounce to `/mala-pata-research --spike`** (mirror of Hard rule #2's bounce to triage), say in one line what is unknown, and stop.
- **Tracer bullet / walking skeleton** is a slicing tactic, NOT a spike: a kept, thin PRODUCTION slice for when the approach is CHOSEN but integration is unproven. Place it FIRST in the DAG as an ordinary organic/loop phase.

## Step 4-bis — Tentative route vs triage decision (contract)

The route you assign to each phase (organic, loop or shot) is an **approximation with TODAY's info**, not a
commitment. The truth is decided at EXECUTION:

- As the roadmap advances, **each phase is passed through `/mala-pata-triage`** (not directly to a lane).
  Triage applies its gate with the CURRENT info of the repo and of the phases already completed.
- Since previous phases **resolve unknowns** (an architecture decision made in phase A
  may close the one phase D had open), a phase forecast as **loop** may arrive as
  **organic** — or one that looked organic may reveal complexity and become **loop**.
- That is why each loop phase declares **the open decision that makes it loop**: it is exactly what
  triage re-checks. If that decision is already resolved on arrival, triage sends it to organic.
- **The roadmap forecasts; triage rules.** Do not treat the tentative route as fixed and do not skip triage
  "because the roadmap already said loop".

## Step 4-ter — Gap analysis: validate that the DAG covers the complete objective

The roadmap **OVER-discovers and proposes; the human TRIMS** at the gate. Never the other way around (the human
discovering what was missing). Do the gap analysis:

- **Desired state** (Step 1: human + domain + intent docs, MECE) **vs current state** (what the
  code already solves, measured in Step 2 with codegraph) = **the gap**. The gap is what the roadmap has to
  cover with phases.
- **Verify each candidate phase against the code BEFORE it enters the DAG.** A dimension the code ALREADY
  solves is NOT a phase — drop it. A phase that assumes a field/mechanism must confirm it is REAL (do not
  propose a phase from the human's words alone). This is the reuse-first check that stops phantom phases.
- **After the gap analysis, RE-RUN Hard rule #2 on the investigated gap.** If the gap has collapsed to ONE
  unit (phases already-solved, criteria that turned out trivial), STOP, say why, and bounce to
  `/mala-pata-triage` — never present a DAG you already know is a single unit.
- Every dimension of the desired state that the human did **NOT request** but the objective implies → is marked as
  **extra-proposal** (not as something you decided alone). **Never add it silently nor discard it
  silently**: it goes to the gate marked.
- **Two levels of proposal** (breadth of the domain source, resolved):
  - **Level 1 — core + adjacent-implied**: dimensions the objective NEEDS or directly implies
    → become **candidate phases** in the DAG (marked extra-proposal if the human did not
    request them).
  - **Level 2 — broad domain**: the rest of the domain's canonical feature-set → **does NOT inflate the DAG**; it is
    listed **compactly as a checklist** ("exists in the domain, this roadmap does NOT cover it") so the human
    can mark whether something gets promoted to a phase. Nothing is hidden, but it does not become a phase by default.
- Take advantage of what the code ALREADY has to enable more than the human imagined (e.g. already
  installed infrastructure that opens up a capability): that is also a gap worth proposing.

## Step 5 — Coverage gate + human gate of the DAG

**Bottom line first (BLUF — THIS is the decision the human makes; show it BEFORE the coverage detail):**
- **Core vs complete:** core = the phases with `Deferrable? = no`; complete = all of them. Read it from the `Deferrable?` column — do not recompute. If the core is 1 phase and the DAG has 5, say so explicitly.
- **Magnitude of the problem:** scope / frequency / severity (from research's "Problem dimension"; if it did not come, measure it here). A small problem with a large DAG is the alarm signal.
- **Cheapest workaround:** the known minimal alternative (an existing tweak, a one-line fix) + its cost, even if it is not the "complete" solution. If it exists, the human has to see it BEFORE approving N phases.
- **Loops:** `<n>` of `<N>` phases are `loop` (the heaviest lane). A roadmap that is mostly loops is a smell — apply the 3-payoff split rule (Step 4) to keep loops few and small.

**Loop justification** (one line per `loop` phase — the open design decision that keeps it a loop; a phase with no genuinely open decision is NOT a loop):
- **<# phase> <name>** — <the design decision that is genuinely open>.

Then the **MANDATORY coverage table** (MECE): each axis of the desired state (Step 1) appears with EXACTLY ONE status. No axis missing nor silently slipped into Level 2 — a desired-state axis not in the table is a **silent drop** (gate fails).

| Axis (desired state) | Status | Phases / reason |
|---|---|---|
| <axis 1> | covered | Phases 1, 3 |
| <axis 2> | covered | Phase 4 |
| <axis 3> | extra-proposal | Phase 7 — you didn't ask; the objective implies it |
| <axis 4> | deferred | <reason> / separate roadmap |
| <axis 5> | → Level 2 | <reason> |

**MECE check:** `axes in Step 1: N · axes in table: N · overlaps: none` — the two counts MUST match.

Level 2 — broad domain NOT covered (checklist; mark whether something gets promoted to a phase):
- [ ] <domain capability 1>   - [ ] <domain capability 2>   - [ ] …

The human signs off on what stays inside (incl. extra-proposals), what is deferred, and whether anything from Level 2 (or an axis sent to Level 2) gets promoted to a phase. **You propose too much; the human trims.**

If the objective is enormous (several large dimensions), explicitly offer the scope decision: **(a)** a multi-dimension roadmap (all), or **(b)** narrow this roadmap to one/some dimensions and the rest in separate roadmaps. The human chooses the scope; you do not decide it alone.

Then present the DAG as the real `## DAG of phases` table — the **COMPACT 4-column shape** `| # | Phase | Kind / Tentative route | Depends on / Deferrable? |`, one line per cell, each phase ONE ROW; **`slug` and the one-line vertical slice go to `## Phases in detail`, never into this table**, and **NEVER the banned per-phase `#: N` stacked block** (the old 8-wide table overflowed the terminal and got unrolled into that block — see that section's rule). The order line carries `Suggested order`, `Parallelizable: {…}`, and `Deferred: {…}` (the `Deferrable? = yes` phases, read from the column — do not recompute).

**Split decisions** (optional — include ONLY when non-obvious cuts were made; omit the whole block when every cut was obvious): one row per non-obvious split, showing which payoff of the 3-payoff rule (Step 4) it earns, plus any rejected over-decomposition so the human sees what was deliberately NOT split.

| Candidate cut | Payoff | Verdict |
|---|---|---|
| <cut> | #1 convert loop→organic · #2 parallelism · #3 isolate risky/irreversible · none | accepted · rejected — <reason> |

Then **wait for OK before writing the `.md`**. Options: **Approve** (write the roadmap with the confirmed scope), **Adjust** (human corrects dimensions/phases/routes/borders/order/scope, you re-present), **Stop**. Do not write without approval.

**Structure:** Minto Pyramid / MECE + INVEST / vertical slices + WBS 100%-rule + dependency DAG. Core-vs-complete / Deferrable / Level-1-2 / tentative-route / 3-payoff split rule = house method.

> **Canonical structural-labels rule — single source of truth.** Apply `_shared/mala-pata-structural-labels.md` verbatim; it supersedes any restatement in this skill. Do not paraphrase or re-derive it.

**Emit every structural label verbatim in English** — in BOTH this Step-5 gate presentation and the written `.md` (the coverage table has ONE shape in both places: `Axis (desired state)` · `Status` · `Phases / reason`; Status tokens `covered` · `extra-proposal` · `deferred` · `→ Level 2`; the DAG table carries ONLY the compact columns `#` · `Phase` · `Kind / Tentative route` · `Depends on / Deferrable?` — `slug` and `Vertical slice (one line)` live in `## Phases in detail`, never in the DAG table): section headers (`Objective coverage`, `Loop justification`, `Split decisions`, `Level 2 — broad domain not covered`, `Large objective`, `Architecture / seams`, `Context and research`, `DAG of phases`, `Phases in detail`), the decision-block labels (`Core vs complete`, `Magnitude of the problem`, `Cheapest workaround`, `Loops`), the order line labels (`Suggested order`, `Parallelizable`, `Deferred`), and the table columns (`Phase`, `slug`, `Kind`, `Tentative route`, `Depends on`, `Deferrable?`, `Verify`, `Status`, `Evidence`, `Candidate cut`, `Payoff`, `Verdict`). Parallelism in the order line uses `//` (e.g. `2 // 3`), not a Unicode symbol. Only the values and content follow the user's language; the labels are never localized.

## Step 6 — Where to save + write the roadmap

> **Canonical `domain` rule — single source of truth.** Apply `_shared/mala-pata-domain-rule.md` verbatim, INCLUDING its mandatory confirmation gate (list existing domains → propose → the human confirms, every time); it supersedes any restatement in this skill. Do not paraphrase or re-derive it.

1. **Where to save — path + DURABLE branch.**
   - **Path**: default **`mala-pata/roadmap/<slug>.md`** (inside the repo, versioned — like the rest of the mala-pata artifacts). Allow override.
   - **Branch — DURABLE, never an ephemeral change/worktree branch.** An ephemeral branch gets deleted in cleanup and the roadmap is stranded (the bug this avoids). Resolve the target: a roadmap for a **feature-in-progress** → that **feature base branch** (it travels with the feature and merges to main with it); a **standalone** objective → the integration default (`main`/`development`); **ambiguous** → ask ONE question `¿En qué rama guardo el roadmap — <feature base> o main?` (recommend the inferred one), then wait.
   - **Write only — do NOT commit or push.** Write the `.md` in the working tree; the skill does NOT create a git commit (auto-committing diverged local `main` from the PR-based remote and left the doc unpushed). Tell the human the path + the durable branch it belongs on so they include it in their normal commit/PR flow — never leave it only on an ephemeral branch that cleanup deletes.
2. Write the `.md` with the format below (absolute paths to operate; `mkdir -p` the folder). Populate `## Objective coverage` (one row per axis, status as approved at the Step-5 gate) and `## Level 2 — broad domain not covered` (the Level-2 checklist) from the Step-5 result — they are persisted so `/mala-pata-gaps` can read them.
3. **Light pointer in engram** for discoverability: `mem_save` topic_key `sdd/<slug>/roadmap`,
   one-line content `Roadmap in file: <absolute path>`. Do not duplicate the content.
4. Respond with the file path + the suggested order of phases to pass to `/mala-pata-triage`.

### Roadmap `.md` format

```markdown
---
objective: <short title of the large objective>
slug: <kebab-case>
project: <project>
domain: <per _shared/mala-pata-domain-rule.md — NEVER blank; ALWAYS confirmed by the human — confirmation gate of _shared/mala-pata-domain-rule.md>
created_at: <ISO 8601>
phases_total: <N>
---

# Roadmap: <objective>

## Large objective
<what is to be achieved, for whom/where, what success looks like — measurable>

## Architecture / seams (Step 3)
<the real borders along which the work splits, anchored to .codegraph/ — modules/interfaces/data>

## Context and research
<relevant findings: how this is solved / patterns / what to reuse from the repo — with refs>

## DAG of phases

Render THIS exact shape — a REAL pipe table, NEVER fenced; **one line per cell**; **each phase is ONE ROW**. It is a **COMPACT 4-column overview** on purpose: it stays narrow so it never overflows the terminal and never gets unrolled. **`slug` and the one-line vertical slice do NOT belong in this table — they live in `## Phases in detail` BELOW** (keyed by the phase `#`/slug), which is the canonical per-phase source `mala-pata-roadmap-radar`/`-orchestrate` read. The per-phase `#: N` block with stacked `Phase:` / `slug:` / `Kind:` / `Tentative route:` / `Depends on:` / `Deferrable?:` labels (one label per line, phases split by `---` rules) is the **BANNED prose shape — it is exactly the error this replaces** (an 8-wide table overflowed the terminal and got unrolled into this stacked block). NEVER expand a cell into a stacked block, NEVER emit a phase as anything but a table row, and NEVER widen the table back by adding columns — compress instead.

| # | Phase | Kind / Tentative route | Depends on / Deferrable? |
|---|-------|------------------------|---------------------------|
| 1 | <name> | code / loop:STANDARD | — / no (core) |
| 2 | <name> | code / organic | 1 / yes |
| 4 | <name> | ops / — | — / yes |
| 3 | <name> | code / loop:LITE | 1 / yes |

> **Tentative route = forecast.** On execution, each phase is passed through `/mala-pata-triage`, which
> re-decides shot/organic/loop with the information of the moment (see Step 4-bis). Previous phases may change
> the route of a later one.

Suggested order (topological): 1 → (2 // 3) → …   ·   Parallelizable: {2, 3}   ·   Deferred: {4, 5}

## Split decisions (optional)
<include ONLY when non-obvious cuts were made; omit this section otherwise>

| Candidate cut | Payoff | Verdict |
|---------------|--------|---------|
| <cut> | #1 convert loop→organic · #2 parallelism · #3 isolate risky/irreversible · none | accepted · rejected — <reason> |

## Objective coverage

| Axis (desired state) | Status | Phases / reason |
|----------------------|--------|-----------------|
| <axis 1 name> | covered | Phases 1, 3 |
| <axis 2 name> | extra-proposal | Phase 7 — not requested; the objective implies it |
| <axis 3 name> | deferred | <reason> / separate roadmap |
| <axis 4 name> | → Level 2 | <reason> |

> One row per axis of the desired state (Step 1); status is exactly one of `covered` / `extra-proposal` / `deferred` / `→ Level 2`.

## Level 2 — broad domain not covered
- [ ] <domain capability 1>
- [ ] <domain capability 2>

## Phases in detail

### Phase 1 — <name>
- **Vertical slice (one line)**: <what it delivers end-to-end — the compact one-line summary; this is where it lives now, NOT in the DAG table>
- **Tentative route**: loop:STANDARD  ·  **Depends on**: —  ·  **Deferrable?**: no (core) | yes
- **Deferrable?**: `no` = core, it has to be done for the value to exist; `yes` = can be done later without breaking the core. It is a business PRIORITY axis, distinct from "Depends on" (which is technical). The gate (Step 5) reads this mark for core-vs-complete.
- **Kind**: `code` (git-tracked; the radar derives state from the commit trailer) | `ops` (external infra/manual — hosting/database/repo-platform settings/paperwork — **no git artifact**) | `spike` (a read-only probe of an unknown approach, tentative route `spike`, run via `/mala-pata-research --spike`; its output is a research finding, not a code commit — state is read from the finding doc, and its dependents stay blocked until it lands).

> **Canonical phase kind — single source of truth.** Apply `_shared/mala-pata-phase-kind.md` verbatim (the `code | ops | spike` kinds and how each proves "done": git / attestation / finding). It freezes the kind→proof mapping; this skill keeps its column. Do not re-derive it.

- **Verify / Status / Evidence** (ops phases ONLY): `Verify:` how a human confirms it (URL / command / health check) · `Status:` pending | done · `Evidence:` env URL / project id / health 200 / date — maintained as the ops work lands; the radar reads this (provenance `[attested]`), since git cannot see ops phases.
- **slug**: `<stable-kebab>` — the change-name it will use when executed (branch `<type>/<slug>`). On execution the landing commit carries the trailer `Mala-Pata-Phase: <slug>`, and `mala-pata-roadmap-radar` matches progress **by that trailer** — not by branch or commit subject, because branches get deleted on cleanup. Unique and stable; do not change it between roadmap versions.
- **Why that route**: <if loop: THE DESIGN decision that makes it loop — what triage re-checks (a decision decidable-with-a-question does NOT go to loop); if organic/shot: "What+Done+Decisions already statable">
- **IN**: <what this phase includes>
- **OUT**: <what it does NOT include — stays for another phase>
- **DoD** (Given/When/Then):
  - [ ] Given <state>, When <action>, Then <observable result>.
- **DoR**: What ✓ · DoD ✓ · Decisions ✓ — the phase is ready to route when these hold.
- **To start**: `/mala-pata-triage <description of this phase>` (triage decides organic/loop/shot with
  the information of the moment; one phase = one unit; use the `slug` above as the change-name so that
  progress can be tracked with `mala-pata-roadmap-radar`).

### Phase 2 — …
(same for each phase)

---
Structure: Minto Pyramid / MECE + INVEST / vertical slices + WBS 100%-rule + dependency DAG. Core-vs-complete / Deferrable / Level-1-2 / tentative-route / 3-payoff split rule = house method.
```

**Timestamps.** Fill every generated timestamp from the machine's local clock — run `date '+%Y-%m-%dT%H:%M:%S%z'` and use its exact output (local time with UTC offset, e.g. `2026-11-01T17:25:40-0500`); never invent the time and never default to UTC.

## Rules

- **Completeness > what was requested**: the roadmap covers the COMPLETE objective (MECE desired state), not just what
  the human listed. Over-discover and propose; the human trims at the gate. Better too much than too little.
- **You do NOT execute**: not triage, not loop, not organic, not code. Only the roadmap.
- **Absolute paths** in commands; relative when talking to the human.
- **Only valid questions**: those of the vagueness gate (Step 0), the open decisions that
  change the DAG (Step 2), where to save (Step 6) and the coverage gate + DAG (Step 5). Nothing about "pace" or
  "artifact store".
- **Redirect to `/mala-pata-triage`** if the objective already fits in a single unit (Hard rule #2).
- Each phase of the roadmap is input for ONE pass of `/mala-pata-triage` (which routes it to organic or
  loop with the information of the moment) — never group them.
- **Stable slug per phase**: assign each phase a unique and stable kebab `slug` (= its change-name when
  executed; branch `<type>/<slug>`). On execution the landing commit carries the trailer
  `Mala-Pata-Phase: <slug>`; that trailer (NOT the branch, which gets deleted on cleanup) is what
  `mala-pata-roadmap-radar` greps to derive progress. For `ops` phases there is no commit — the radar
  reads their declared `Status`/`Evidence` instead. Do not change it between roadmap versions.
- **`Deferrable?` per phase**: mark each phase `no` (core — needed for the value to exist) or `yes`
  (can wait without breaking the core). It is business priority, NOT the technical dependency (`Depends on`).
  The gate (Step 5) READS this column for core-vs-complete; it does not recompute it. A roadmap does NOT leave anything
  "out" (it covers everything, ideally better-too-much); what can wait is marked deferrable, not discarded.
