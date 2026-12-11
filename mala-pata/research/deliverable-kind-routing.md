---
idea_slug: deliverable-kind-routing
project: mala-pata-skills
domain: mala-pata-suite
roadmap: none
verdict: PROCEED
created_at: 2026-12-11T15:50:08-0500
next: triage
size_signal: multi-unit
kind: research
---
# Research: route the whole pipeline by DELIVERABLE KIND (code is only one)

## Verdict: PROCEED
The suite ALREADY has the exact concept — `phase-kind` (`code|ops|spike`), "the NATURE of the work, orthogonal to its route; WHAT it produces and HOW completion is PROVEN" — but it is roadmap-local and code-defaulted. Generalizing it into a suite-wide deliverable-kind that `/mala-pata-triage` (and research's handoff, and roadmap) route by is an EXTENSION of a proven mechanism, not a new system. It is multi-unit (touches the router, the kind vocabulary, per-kind executors, the radars) with a real open fork (the ideation/design executor), so it is a roadmap candidate.

## Raw idea (what you asked)
A research AND a triage must be able to lead NOT necessarily to code but to a deliverable of another kind — a PDF, an `.md`, an ideation. A roadmap could be ALL investigations / docs and NO code — e.g. an ideation for a prototype screen. Today the pipeline (`research → triage → shot/organic/loop/roadmap`) assumes the outcome is CODE.

## Discover

### How it's done today + limits (with sources)
The authoritative pattern is **separating the "kind of work / deliverable" from the "how it is executed"** — exactly what the suite's own `phase-kind.md` already does (kind orthogonal to route) and what pipeline/CI systems call a "job type". No external framework needed: the suite is ahead of the generic practice here; the limit is purely that the concept is not applied suite-wide.

### What exists in the code (real anchoring)
- **The concept already exists:** `_shared/phase-kind.md` defines `code | ops | spike`, frozen, "orthogonal to route; WHAT it produces and HOW done is proven", each with a radar provenance (`[git]` / `[attested]` / `[finding]`). This is the deliverable-kind idea — it just lacks `doc` and `ideation/design`, and lives only in the roadmap.
- **It is roadmap-local:** consumers are ONLY `/mala-pata-roadmap`, `-radar`, `-orchestrate(-start)` (grep). `/mala-pata-triage` has NO kind dimension — it routes solely to code lanes (`shot/organic/loop/roadmap`). `/mala-pata-research` ALWAYS hands off to triage assuming code downstream.
- **Non-code executors already exist** (potential per-kind targets): `runbook`/`dossier`/`standards`/`walkthrough` (produce `.md` docs), `art` (visual judgment / design director), `research` (research doc / spike finding), `skill` (owned suite meta-artifact). None are reachable FROM triage by a kind.
- **Roadmap already runs non-code phases:** `ops` (human-attested, no tab) and `spike` (research, re-entered) — so "a roadmap with no code" is PARTLY supported; extending `phase-kind` to `doc`/`ideation` makes an all-non-code roadmap first-class.
- **No `doc`/`ideation`/`pdf`/"deliverable kind" anywhere** (grep clean) — the generalization is genuinely new, not a reinvention.
- Relation: the prior `global-config-assembler` research (built) and the "meta-work lane" idea are a SUBSET — "suite-meta" is a target/executor concern that rides this same kind-aware triage.

### Jobs-to-be-done
As the suite user, I need triage/research/roadmap to recognize that an objective's deliverable may be a doc, an ideation, or pure research — not code — and route it to the right non-code executor, so I can run (and decompose into a roadmap) work that produces docs/ideations/designs with the same discipline, instead of the pipeline dead-ending at "pick a code lane".

### Problem dimension (scope / frequency / severity — with evidence; mark what you asked)
- **Scope:** the ROUTER (triage) + the kind vocabulary (`phase-kind.md`) + research's handoff + the radars' provenance + the per-kind executors (some exist, some missing). [verified: the consumers + the code-only lanes].
- **Frequency:** every non-code objective (a doc, an ideation, a research-only roadmap) currently has no clean route. [inferred].
- **Severity:** medium — the work can still be done ad-hoc (invoke an authoring skill directly), but it bypasses triage/roadmap discipline and completeness. [inferred].

### Problem vs proposed solution
| Piece | Class | Evidence | Provenance |
|---|---|---|---|
| Extend `phase-kind` with `doc` + `ideation/design` | necessary | phase-kind.md has only code/ops/spike | [verified] |
| Promote kind from roadmap-local to a TRIAGE routing dimension | necessary | triage has no kind; only code lanes | [verified] |
| Per-kind executor map (doc→authoring skills, ideation→?, research→research/spike, ops→attested, code→lanes) | necessary | the authoring skills exist but aren't routed to | [verified] |
| Per-kind "done proof" + radar provenance (`[file]`/`[attested]`) | necessary | radar reads code from git only | [verified] |
| Roadmap of all-non-code phases | already-partly-exists | ops/spike phases already run non-code | [verified] |
| PDF specifically | derivable | pdf is a RENDER target of a `doc` (md→pdf), not a separate kind | [inferred] |
| Ideation/prototype-screen executor | necessary — but APPROACH-OPEN | reuse `art` (visual director) vs a new ideation lane — unknown | [inferred] |
| Research's handoff becomes kind-aware | necessary | research always assumes triage→code | [verified] |

## Heilmeier Catechism
| # | Question | Answer | Provenance |
|---|---|---|---|
| 1 | What are you trying to do? | Make the pipeline route by WHAT the objective produces (code, doc, ideation, research, ops), not assume code. | [noted] |
| 2 | How is it done today + limits? | `phase-kind` (code/ops/spike) does it, but only inside a roadmap; triage/research are code-only. | [verified] |
| 3 | What is new / why will it work? | Promote the existing phase-kind to a suite-wide deliverable-kind triage routes by; reuse the authoring skills as executors. Works because the concept + most executors already exist. | [verified] |
| 4 | Who cares / difference? | The suite user: doc/ideation/research objectives get first-class routing + roadmap decomposition, not ad-hoc. | [assumed — confirm the priority] |
| 5 | Risks? | Triage is the core router everything consumes (high-risk contract); a bad kind taxonomy or detection rule misroutes work. | [verified] |
| 6 | Cost / time? | Multi-unit: kind vocab extension + triage routing + executor map + radar provenance + research handoff; a roadmap decomposes it. | [noted] |
| 7 | Exams of success? | A doc/ideation/research objective routes to its non-code executor from triage; a roadmap can be 100% non-code and its radar reads each phase by the right provenance; code stays the default and is unaffected. | [assumed — confirm] |

## Define — sharpened idea (draft for triage)
- **What:** generalize `phase-kind` into a suite-wide DELIVERABLE-KIND dimension — `code | doc | ideation | design | research | spike | ops` (human-decided: `spike` stays first-class; `ideation` and `design` are separate kinds) — that `/mala-pata-triage` detects and routes by, with a per-kind executor map, and make research's handoff + the radars kind-aware.
- **Why:** so research/triage/roadmap support non-code outcomes (doc/pdf/md, ideation, pure-research roadmap) with the same discipline, not only code.
- **DoD-1:** Given a non-code objective (a doc), When triaged, Then triage routes to the doc executor (an authoring skill), not a code lane.
- **DoD-2:** Given an ideation objective (a prototype screen), When triaged, Then it routes to the ideation/design executor.
- **DoD-3:** Given a roadmap of only research/doc phases, When its radar reads them, Then each is proven by its kind's provenance (`[file]`/`[finding]`/`[attested]`), never "no git → pending".
- **DoD-4:** Given a `code` objective, When triaged, Then behavior is unchanged (code is the default kind).
- **Decisions already made:** reuse `phase-kind.md` as the base (extend, don't replace); reuse the authoring skills as executors; code stays the default; pdf is a render target of `doc`, not a kind.
- **Open decisions:** the **detection rule** triage uses (how it infers the kind from the request) — the real crux; the per-kind executor for the kinds that lack one. RESOLVED by the human: `spike` stays a first-class kind (roadmaps must keep producing spike phases); `ideation` and `design` are separate kinds (no `/`).
- **Risk:** medium-high — triage is a contract the whole suite consumes; changing its routing is a mirrored-contract change.
- **Spike candidate:** the per-kind EXECUTOR MAP in general — most kinds reuse an existing skill (`doc`→authoring skills, `research`→research, `ops`→attested, `code`→lanes); the open ones are the kinds that have no obvious executor yet (e.g. `ideation/design`, of which "a prototype screen" is just ONE instance — an example, NEVER the scope). A spike names the executor for each open kind and what that kind's deliverable concretely is. The real crux is the GENERAL principle — triage/roadmap route by kind — not any single example.
- **Size signal:** multi-unit — it touches the router + vocab + executors + radars with an open fork; a roadmap is the deterministic vehicle.

## Proposed additions (completeness sweep — what the objective needs, NOT requested)
Frame swept: process / tooling (a routing + taxonomy mechanism — swept for taxonomy completeness, detection, per-kind executor, per-kind done-proof, radar provenance, roadmap-of-non-code, research handoff, backward-compat)
| Addition | Why the objective needs it | Provenance |
|---|---|---|
| Per-kind "done proof" + radar provenance for `doc`/`ideation` | a non-code phase can't be proven by git; the radar must read it by kind or it reports false-pending | [verified] |
| Research handoff becomes kind-aware | research always hands to triage assuming code; a doc/ideation finding must carry its kind | [verified] |
| Detection rule (how triage infers the kind) | without it the routing is ambiguous — the real design crux after the taxonomy | [inferred] |
| Backward-compat: `code` stays the default | the whole existing suite is code-routed; the change must not alter code behavior | [verified] |
| PDF = render target of `doc`, not a kind | keeps the taxonomy small; md→pdf is an executor option | [inferred] |
| Fold the prior "meta-work lane" idea in | suite-meta is a target that rides this kind-aware triage; don't build it twice | [verified] |

## DoR (hand-off gate): What ✓ · Why ✓ · DoD(s) ✓ (every requested rule covered) · Decisions ✓
Completeness: frame process/tooling · lenses swept 8 · missing 6 · forks 1 (spike candidates 1)

## Handoff
PROCEED → `/mala-pata-triage deliverable-kind-routing`. size_signal multi-unit (a roadmap candidate: router + vocab + executors + radars) with one spike candidate (the ideation/design executor). Triage decides roadmap-or-not and the lane per unit.

Structure: Heilmeier Catechism (DARPA) + Double Diamond (Design Council) + objective-completeness (gap analysis / MECE / ISO 25010) + spike (Cynefin / XP spike). Verdict / size-signal / Spike-candidates = house method.
