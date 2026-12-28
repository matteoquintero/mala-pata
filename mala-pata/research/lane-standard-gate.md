---
idea_slug: lane-standard-gate
project: mala-pata-skills
domain: mala-pata-suite
roadmap: none
verdict: PROCEED
created_at: 2026-12-28T16:39:11-0500
next: triage
size_signal: multi-unit
---
# Research: Lane standard-conformance entry gate (+ icebox escape valve + start table)

## Verdict: PROCEED
The pivotal decision is made (blocking gate WITH an icebox escape valve); the mechanism half already exists (`_shared/standard-grounding.md`, `/mala-pata-icebox`, close tables, open-decision gates), so this is a deliberate hardening the advisory canonical itself foresaw — not new infrastructure. Residual forks are design-level for the executing lane, not research blockers.

## Raw idea (what you asked)
Every execution lane (shot, organic, loop) must, BEFORE doing the work, run a gate that checks whether what is being built (code / visual / whatever) has a captured standard in `/mala-pata-standards`. If an approved standard exists → ground against it. If NOT → force a standard-creation phase before the work, with human approval. Plus: (a) at least one question for doubts triage did not resolve, in-lane; (b) a status table at the START of the lane (the close table already exists). Research asked: what things you do NOT need to review to start (the minimal "ready to start" set). Decision taken during research: the gate BLOCKS on every lane, but the human can choose to freeze a missing standard into a standards ICEBOX instead of creating it synchronously, because "los estándares no se pueden orquestar sin humano".

## Discover

### How it's done today + limits (with sources)
- **Definition of Ready (DoR) vs Definition of Done (DoD):** DoR is the entry gate (can we START?), DoD the exit gate (is it DONE?). The suite already emits a `DoR: What ✓ · DoD ✓ · Decisions ✓` line in triage/organic/loop. ([Atlassian — DoR](https://www.atlassian.com/agile/project-management/definition-of-ready), [Scrum Alliance — DoD vs DoR](https://resources.scrumalliance.org/Article/definition-vs-ready))
- **Limit of current practice — authoritative caution:** a *stringent* DoR "can distract teams from the goal"; teams are advised to treat it as an experiment and keep it light ([Scrum Alliance — pros/cons DoR](https://resources.scrumalliance.org/Article/pros-cons-definition-ready)). This grounds the "what NOT to review to start" ask: the entry gate must stay MINIMAL and must NOT re-run DoD-level checks (tests, CI, full conformance) — those are exit checks.
- Minimal DoR items per the sources: no blockers the team cannot handle, and the info/skills needed to finish. The standards-gate is a DoR-style entry check (does an approved standard cover this?), not an exit conformance audit.

### What exists in the code (real anchoring)
- `_shared/standard-grounding.md` **already exists** and is **deliberately ADVISORY** — verbatim: *"a nudge, not a gate... it does not block or add a ceremony. If no approved standard covers the case, proceed best-effort — do not stall"* and *"Hardening a specific skill into a real conformance check is a separate, deliberate change."* This ask IS that separate deliberate change.
- It is wired (as advisory) into `mala-pata-shot/SKILL.md:21`, `mala-pata-organic-start/SKILL.md:23`, `mala-pata-loop-start/SKILL.md:30` (and organic/loop kickoff generators).
- **Close status tables already exist** in all three lanes: `mala-pata-shot/SKILL.md:58` (Step 6, frozen Milestone labels), organic-start Step 8, loop-start Step 5. A **START table does not exist** anywhere.
- **Open-decision / product-discovery gates already exist** in organic/loop/shot/triage (the "ask the open decisions, do NOT invent them" gate). Piece (a) is largely already covered.
- `/mala-pata-icebox` (v0.5.1) is a flat append-only list of one-line cubes (one DoD each), domain-scoped, write-only — a perfect fit for "missing standard" cubes. Its radar (`mala-pata-icebox-radar`) and defrost already exist.
- `/mala-pata-standards` captures standards via an approve-each-rule (human, heavy) pass — confirming "standards cannot be orchestrated without a human".
- The suite repo itself has **zero** `mala-pata/standards/` — most projects start standard-less, which is why a pure block-everything gate would paralyze and why the icebox valve is essential.

### Jobs-to-be-done
As the suite owner, I need every lane to force a conscious standards check before building (conform if one exists, capture the gap if not), so that work never silently diverges from a convention and de-facto standards never slip in unreviewed — without stalling the whole suite while standards are still being captured.

### Problem dimension (scope / frequency / severity — with evidence; mark what you asked)
- **Scope:** every execution lane (shot/organic/loop) + their `-start` runners + the shared grounding canonical + the icebox. [verified against code]
- **Frequency:** fires on every lane run — i.e. on essentially all execution. [verified]
- **Severity:** high leverage both ways — it is the mechanism that keeps output conformant, but mis-scoped it paralyzes all work (the suite has zero captured standards today). The icebox valve is what keeps severity on the right side. [asked + verified]

### Problem vs proposed solution
| Piece | Class | Evidence | Provenance |
|---|---|---|---|
| Standard-grounding check per lane | necessary (harden advisory→gate) | `_shared/standard-grounding.md` is advisory-only | [noted] |
| Block when no approved standard covers the work | necessary (new blocking behavior) | advisory says "proceed best-effort, do not stall" | [noted] |
| Icebox escape valve for missing standards | necessary (avoids paralysis) | `/mala-pata-icebox` exists; user decision | [asked] |
| Force standard-creation synchronously (no icebox) | derivable/relaxed into the icebox choice | standards need a human; user chose create-OR-icebox | [asked] |
| At least one question for unresolved triage doubts | already-exists (maybe strengthen) | product-discovery gates in organic/loop/shot/triage | [noted] |
| Status table at START of lane | necessary (new) | only close tables exist today | [noted] |
| Status table at close | already-exists | shot Step 6 · organic-start Step 8 · loop-start Step 5 | [noted] |

## Heilmeier Catechism
| # | Question | Answer | Provenance |
|---|---|---|---|
| 1 | What are you trying to do? | Make every lane consciously check "is there an approved standard for this?" before building; conform if yes, capture the gap (create or icebox) if no. | [asked] |
| 2 | How is it done today, and the limits? | Advisory nudge (`standard-grounding.md`) that is silently skippable; no block, no capture. DoR practice warns a heavy entry gate distracts from the goal. | [noted] |
| 3 | What is new, and why will it work? | Blocking gate + icebox escape valve (reuse). Works because the icebox removes the paralysis that killed a pure block (standards can't be auto-made). | [noted] |
| 4 | Who cares? | The suite owner — conformance + no de-facto standards slipping in unreviewed. | [asked] |
| 5 | Risks? | Friction / paralysis if the gate's scope is too broad; mitigated by the `n/a` verdict for non-convention work + the icebox valve. | [noted] |
| 6 | Cost / how long? | Multi-unit: several skills (3 lanes + runners + a shared canonical + icebox convention). Order of a small roadmap or a loop. | [noted] |
| 7 | Intermediate/final exams of success? | The DoDs below. | [asked] |

## Define — sharpened idea (draft for triage)
- **What:** a blocking, DoR-style standard-conformance **entry gate** in every lane, with an icebox escape valve for missing standards, plus a start status table.
- **Why:** output never silently diverges from a captured convention, and gaps are tracked instead of skipped — without stalling a standard-less suite.
- **DoD-1 (gate, standard exists):** Given a lane running on a surface a standard covers, When the entry gate runs and an `approved` standard exists, Then the work is grounded/conformed to it before proceeding.
- **DoD-2 (missing → human choice):** Given the entry gate and NO `approved` standard covers the surface, When it runs, Then the lane STOPS and offers {create now via `/mala-pata-standards` | freeze the missing standard as a cube via `/mala-pata-icebox`}, proceeding only after a choice — never auto-creating, never silently skipping.
- **DoD-3 (n/a surface):** Given work with no convention surface (e.g. a pure-logic fix), When the gate runs, Then it records `n/a — no standard applies` and proceeds without forcing create/icebox.
- **DoD-4 (start table):** Given a lane opens, When it starts, Then it prints a start status table (DoR state: What/DoD/Decisions + gate verdict + open-question status) and does NOT re-run exit/DoD checks.
- **DoD-5 (open-doubt question):** Given triage left a doubt unresolved, When the lane starts, Then it surfaces at least one in-lane question for it before the work.
- **Decisions already made:** gate blocks on every lane; missing standard → create-or-icebox (never auto-create); start table mirrors the existing close table; entry gate stays minimal (no exit checks). Reuse `/mala-pata-icebox` for missing-standard cubes.
- **Open decisions:** (1) does "proceed after icebox" continue the SAME work now with the gap tracked, or defer the work too? (lean: proceed now); (2) exact definition of "surface where a standard applies" (visual/UI/reusable convention vs everything); (3) one shared `_shared/standard-gate.md` canonical vs editing each lane inline.
- **Risk:** friction/paralysis if mis-scoped; this gate sits on every execution path (blast radius = all lanes). Mitigated by DoD-3 + the icebox valve.
- **Size signal:** multi-unit — distinct vertical slices (gate hardening, icebox-standards integration, start table) plus open architecture decisions.

## Proposed additions (completeness sweep — what the objective needs, NOT requested)
Frame swept: process (5 lenses: trigger · gate logic · escape path · visibility · persistence/seam)
| Addition | Why the objective needs it | Provenance |
|---|---|---|
| A NEW `_shared/standard-gate.md` instead of rewriting `standard-grounding.md` | art/research/triage rely on the advisory nudge; a blocking gate must not silently redefine it for them | [inferred] |
| A fixed **standards-icebox** slug + domain convention | missing-standard cubes need a consistent home so `defrost`/`radar` can find them later | [inferred] |
| Surface iceboxed missing-standards in a radar (reuse `mala-pata-icebox-radar`) | parked standard gaps must not rot silently | [inferred] |
| Record the gate verdict in the `.phase-status.json` marker | so orchestrated lanes surface the gate outcome at the central merge gate, not only standalone runs | [inferred] |

## DoR (hand-off gate): What ✓ · Why ✓ · DoD(s) ✓ (every requested rule covered) · Decisions ✓
Completeness: frame process · lenses swept 5 · missing 4 · forks 3 (spike candidates 0)

## Handoff
→ `/mala-pata-triage lane-standard-gate` — pass the Define draft. Size signal multi-unit is a hypothesis; triage rules roadmap-or-not (this likely decomposes into: harden grounding→gate · wire start table across lanes · standards-icebox convention+radar). The open decisions mark it design-open (likely loop or roadmap).

Structure: Heilmeier Catechism (DARPA) + Double Diamond (Design Council) + objective-completeness (gap analysis / MECE / ISO 25010) + spike (Cynefin / XP spike). Verdict / size-signal / Left-OUT / Spike-candidates = house method.
