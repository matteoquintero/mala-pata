---
objective: Lane standard-conformance entry gate (+ icebox escape valve + start table)
slug: lane-standard-gate
project: mala-pata-skills
domain: mala-pata-suite
created_at: 2026-12-28T18:53:19-0500
phases_total: 4
---

# Roadmap: Lane standard-conformance entry gate

## Large objective
Every execution lane (`shot`, `organic`, `loop`) must, BEFORE doing the work, run a blocking DoR-style gate that checks whether the surface being built has an `approved` captured standard (`/mala-pata-standards`). If one exists → ground/conform to it. If none covers the surface → STOP and offer the human {create now via `/mala-pata-standards` | freeze the gap as a cube via `/mala-pata-icebox`}, never auto-creating, never silently skipping. Pure non-convention work records `n/a` and proceeds. Plus: a start status table at lane open (mirroring the existing close table) and at least one in-lane question for a doubt triage left unresolved. Success = no lane output silently diverges from a captured convention, gaps are tracked instead of skipped, and a standard-less suite is not paralyzed.

## Architecture / seams (Step 3)
Four real borders:
1. **The grounding canonical** — `_shared/standard-grounding.md` is advisory by design (verbatim: *"a nudge, not a gate... Hardening a specific skill into a real conformance check is a separate, deliberate change."*) and is wired into 8 skills, 5 of which (`art`, `research`, `triage`, `roadmap`, `walkthrough`) must KEEP the nudge. The blocking gate therefore lands in a NEW `_shared/standard-gate.md`, not a rewrite of the advisory.
2. **The three execution lanes + runners** — `mala-pata-shot/SKILL.md` (standalone, no worktree), `mala-pata-organic-start/SKILL.md`, `mala-pata-loop-start/SKILL.md`. Each references the advisory today (shot:21, organic-start:23, loop-start:30); each gains the gate call, a start table, and the open-doubt question.
3. **The icebox escape valve** — `/mala-pata-icebox` writes domain-scoped cubes to `mala-pata/icebox/<slug>.md`; `mala-pata-icebox-radar` surfaces them. The missing-standard arm of the gate reuses this; it needs a fixed home (slug/domain convention) so parked gaps are findable.
4. **The orchestration marker** — `_shared/phase-status.md` (`.phase-status.json`) carries no `gate` field; orchestrated lanes (`*-orchestrate-start`) read the marker at the central merge gate.

## Context and research
Source: `mala-pata/research/lane-standard-gate.md` (verdict PROCEED, size multi-unit, 5 DoDs). Key findings reused: the mechanism half already exists (advisory canonical + icebox + close tables + open-decision gates), so this is a deliberate hardening the advisory itself foresaw — not new infrastructure. DoR practice (Atlassian / Scrum Alliance) warns a *stringent* entry gate "distracts from the goal", which grounds the minimal-entry rule: the gate is a DoR check (is a standard covered?), NEVER an exit/DoD conformance audit (tests/CI). The suite has zero captured standards today, so the icebox escape valve + `n/a` verdict are what keep a block-everything gate from paralyzing all work. Standards cannot be orchestrated without a human (`/mala-pata-standards` is approve-each-rule), which is why the missing-standard path offers create-OR-icebox rather than auto-creating.

## DAG of phases

| # | Phase | Kind / Tentative route | Depends on / Deferrable? |
|---|-------|------------------------|---------------------------|
| 1 | standard-gate canonical | code / loop:LITE | — / no (core) |
| 2 | wire gate + start table + open-doubt into 3 lanes | code / organic | 1 / no (core) |
| 3 | gate verdict in phase-status marker | code / organic | 2 / yes |
| 4 | standards-gap radar surfacing | code / organic | 1 / yes |

> **Tentative route = forecast.** On execution, each phase is passed through `/mala-pata-triage`, which re-decides shot/organic/loop with the information of the moment (see Step 4-bis). Previous phases may change the route of a later one — in particular, once Phase 1 fixes the surface-detection definition, Phase 2's wiring is plain organic.

Suggested order (topological): 1 → 2 → (3 // 4)   ·   Parallelizable: {3, 4}   ·   Deferred: {3, 4}

## Split decisions

| Candidate cut | Payoff | Verdict |
|---------------|--------|---------|
| canonical (P1) vs lane-wiring (P2) | #1 convert loop→organic | accepted — keeps the loop to the canonical's surface-detection design only; the 3-lane wiring drops to organic |
| start table / open-doubt split out of P2 | none | rejected — DoD-4's start table displays the gate verdict, so it couples to the lane-entry experience; splitting earns no payoff |

## Objective coverage

| Axis (desired state) | Status | Phases / reason |
|----------------------|--------|-----------------|
| Gate logic (exists→ground · missing→stop+choice · n/a) | covered | Phase 1 (DoD-1,2,3) |
| Escape valve (icebox home for missing standards) | covered | Phase 1 (names the home) |
| Lane integration (gate fires in shot/organic/loop) | covered | Phase 2 |
| Start status table (DoR state + gate verdict) | covered | Phase 2 (DoD-4) |
| In-lane open-doubt question | covered | Phase 2 (DoD-5) |
| Orchestration surfacing (gate verdict in marker) | extra-proposal | Phase 3 — not requested; orchestrated lanes need it at the central merge gate |
| Gap visibility (radar for parked standard-gaps) | extra-proposal | Phase 4 — not requested; parked gaps must not rot silently |

> One row per axis of the desired state (Step 1); status is exactly one of `covered` / `extra-proposal` / `deferred` / `→ Level 2`. MECE check: axes 7 · table 7 · overlaps none.

## Level 2 — broad domain not covered
- [ ] CI-level conformance enforcement (an EXIT check, not an entry gate — out of this objective's DoR scope)
- [ ] auto-capturing a standard from repeated patterns (that is `/mala-pata-standards`' job, not the gate's)

## Phases in detail

### Phase 1 — standard-gate canonical
- **Vertical slice (one line)**: a new `_shared/standard-gate.md` that defines the blocking entry gate (surface detection → ground | stop+{create|icebox} | n/a), minimal by construction, and names the standards-icebox home — consumable by any lane.
- **Tentative route**: loop:LITE  ·  **Depends on**: —  ·  **Deferrable?**: no (core)
- **Kind**: code (git-tracked shared canonical; a contract the lanes consume)
- **slug**: `standard-gate-canonical`
- **Why that route**: the genuinely open design decision is how the gate decides a surface is "in scope for a standard" without paralyzing a standard-less suite (bounded by what `/mala-pata-standards` actually captures: visual + interaction/layout), plus research open-decision #1 (does "proceed after icebox" continue the work now with the gap tracked, or defer it). Scoped design with tradeoffs → loop:LITE. If triage finds the surface definition obvious on arrival, it drops to organic.
- **IN**: the `_shared/standard-gate.md` canonical — the three verdicts (ground / stop+choice / n/a), the create-OR-icebox human choice (never auto-create, never silently skip), the minimal-entry rule (NO exit/DoD checks), a single gate-verdict line format, and the fixed standards-icebox slug/domain convention the missing-standard arm writes to.
- **OUT**: wiring it into any lane (Phase 2); the marker field (Phase 3); the radar (Phase 4); any change to `standard-grounding.md` (it stays advisory for art/research/triage/roadmap/walkthrough).
- **DoD** (Given/When/Then):
  - [ ] DoD-1: Given a lane on a surface a standard covers, When the gate runs and an `approved` standard exists, Then the work is grounded/conformed to it before proceeding.
  - [ ] DoD-2: Given the gate and NO `approved` standard covers the surface, When it runs, Then the lane STOPS and offers {create now via `/mala-pata-standards` | freeze as a cube via `/mala-pata-icebox` at the named home}, proceeding only after a choice.
  - [ ] DoD-3: Given work with no convention surface, When the gate runs, Then it records `n/a — no standard applies` and proceeds without forcing create/icebox.
- **DoR**: What ✓ · DoD ✓ · Decisions ✓ (surface-detection scope is the loop's design decision).
- **To start**: `/mala-pata-triage standard-gate-canonical` (one phase = one unit; use the slug as change-name so `mala-pata-roadmap-radar` can track it).

### Phase 2 — wire gate + start table + open-doubt into the 3 lanes
- **Vertical slice (one line)**: `shot`, `organic-start` and `loop-start` each call the Phase-1 gate at entry, print a start status table (DoR state + gate verdict + open-question status), and ask one in-lane question for a doubt triage left unresolved.
- **Tentative route**: organic  ·  **Depends on**: 1  ·  **Deferrable?**: no (core)
- **Kind**: code (mirrored lane prompts — a contract others consume; this is the behavior users see)
- **slug**: `lane-gate-wiring`
- **Why that route**: What+Done+Decisions are statable once Phase 1 fixes the gate semantics; it is one coherent change (the lane-entry experience) replicated across 3 skills. No open design decision → organic.
- **IN**: the gate call wired into `mala-pata-shot/SKILL.md`, `mala-pata-organic-start/SKILL.md`, `mala-pata-loop-start/SKILL.md`; a start status table in each (mirroring the existing close table — shot Step 6, organic-start Step 8, loop-start Step 5); the DoD-5 open-doubt question in each.
- **OUT**: the gate's internal logic (Phase 1); the orchestration marker field (Phase 3); the kickoff generators `organic`/`loop` (they already carry the advisory reference; the gate fires in the `-start` runners, not the generators) unless Phase-1's design says otherwise.
- **DoD** (Given/When/Then):
  - [ ] DoD-4: Given a lane opens, When it starts, Then it prints a start status table (What/DoD/Decisions + gate verdict + open-question status) and does NOT re-run exit/DoD checks.
  - [ ] DoD-5: Given triage left a doubt unresolved, When the lane starts, Then it surfaces at least one in-lane question for it before the work.
  - [ ] The Phase-1 gate (DoD-1,2,3) actually fires on each of the three lanes.
- **DoR**: What ✓ · DoD ✓ · Decisions ✓ (pending Phase 1).
- **To start**: `/mala-pata-triage lane-gate-wiring`.

### Phase 3 — gate verdict in phase-status marker
- **Vertical slice (one line)**: the `.phase-status.json` marker (`_shared/phase-status.md`) gains a `gate` field so orchestrated lanes surface the standards-gate outcome at the central merge gate, and the orchestrate-start readers show it.
- **Tentative route**: organic  ·  **Depends on**: 2  ·  **Deferrable?**: yes
- **Kind**: code (marker schema is a contract the orchestrators consume — high-risk item 3; its own commit)
- **slug**: `gate-verdict-in-marker`
- **Why that route**: an additive optional field + its readers; specifiable once the gate (P1) and its lane wiring (P2) exist. No design fork → organic. Deferrable because it only matters for orchestrated (wave) runs; standalone lanes already show the verdict in the start/close tables.
- **IN**: a `gate` field in the `_shared/phase-status.md` schema (`grounded | missing-create | missing-icebox | n/a`); `organic-orchestrate-start` and `roadmap-orchestrate-start` reading it at the merge gate.
- **OUT**: the gate logic (P1); the lane tables (P2).
- **DoD** (Given/When/Then):
  - [ ] Given an orchestrated lane finishes, When it writes `.phase-status.json`, Then the marker carries the gate verdict, and the orchestrator surfaces it at the central merge gate.
- **DoR**: What ✓ · DoD ✓ · Decisions ✓ (pending Phases 1-2).
- **To start**: `/mala-pata-triage gate-verdict-in-marker`.

### Phase 4 — standards-gap radar surfacing
- **Vertical slice (one line)**: parked missing-standard cubes (frozen by the gate's icebox arm) are surfaced through the existing `mala-pata-icebox-radar` so gaps do not rot silently.
- **Tentative route**: organic  ·  **Depends on**: 1  ·  **Deferrable?**: yes
- **Kind**: code (reuse of the existing radar; its own slice)
- **slug**: `standards-gap-radar`
- **Why that route**: reuse of `mala-pata-icebox-radar` scoped to the standards-icebox home Phase 1 names; specifiable, no design fork → organic. Deferrable — the gate's icebox arm already captures gaps (Phase 1); this only makes them visible in one place. Could collapse to a shot on arrival if the radar already groups by domain with no change needed.
- **IN**: surface the standards-icebox cubes in `mala-pata-icebox-radar` (and/or `mala-pata-domain-radar`) output, keyed by the Phase-1 slug/domain convention.
- **OUT**: the gate (P1); the lane wiring (P2); the marker (P3).
- **DoD** (Given/When/Then):
  - [ ] Given one or more missing-standard cubes were frozen, When the radar runs on the standards-icebox home, Then it lists the parked standard-gaps with their status.
- **DoR**: What ✓ · DoD ✓ · Decisions ✓ (pending Phase 1).
- **To start**: `/mala-pata-triage standards-gap-radar`.

---
Structure: Minto Pyramid / MECE + INVEST / vertical slices + WBS 100%-rule + dependency DAG. Core-vs-complete / Deferrable / Level-1-2 / tentative-route / 3-payoff split rule = house method.
