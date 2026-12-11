# Deliverable-kind executor map — mala-pata single source of truth

Canonical for WHO executes each deliverable kind (`_shared/mala-pata-phase-kind.md`) and WHAT proves it
done. `/mala-pata-triage` detects the kind of a request and routes it here; `/mala-pata-roadmap` routes
each phase by its kind; the radars read completion by the kind's provenance. The kind says WHAT is
produced; this file says WHICH skill produces it.

> **Code is the DEFAULT, not the only, executor.** A request with no non-code signal is `code` and takes
> the lane gate as before. Every other kind is declared and routed to its own executor below.

## Detection — infer the kind from the request's INTENT (not its medium)

Triage reads what the request wants to PRODUCE, by intent verb + object. First match wins; `code` is the
fallback. This is a judgment cue, not a keyword gate — on a real tie, triage asks ONE question.

| Kind | Intent signal (examples, not exhaustive) |
|---|---|
| `code` | build / change / fix / add / implement / refactor a behavior in a product repo (DEFAULT) |
| `doc` | document / capture / write up / explain / a manual / a report / a guide / a `.pdf` |
| `ideation` | ideate / brainstorm / explore options / "what could we do" / directions / concepts |
| `design` | design / spec / define the shape / a UI / an architecture / a flow / a prototype's structure |
| `research` | investigate / find out / evidence / "how is X done" / compare approaches (deliverable = the findings) |
| `spike` | probe a BROAD unknown that BLOCKS a decision (bounded, re-enters triage) — `/mala-pata-research --spike` |
| `ops` | provision / deploy / configure / a manual environment action (no code diff) |

## The executor map

| Kind | Executor | Done proof | Provenance |
|---|---|---|---|
| `code` | the lane gate → `/mala-pata-shot` \| `/mala-pata-organic` \| `/mala-pata-loop` (or `/mala-pata-roadmap` if multi-unit) | git reality | `[git]` |
| `doc` | the matching authoring skill by doc-type: `/mala-pata-runbook` (procedure) · `/mala-pata-dossier` (discovery) · `/mala-pata-standards` (standard) · `/mala-pata-walkthrough` (how-to / test doc); a doc-type with no dedicated skill is authored directly to a declared `.md` (rendered to `.pdf` on request) | the artifact file + a human read it | `[file]` |
| `ideation` | the visual case → `/mala-pata-art` (design director) for UI/visual; otherwise a divergent pass (research-style, options not findings) authored to a declared `.md` | the options artifact + a human picked / signed off | `[file]` |
| `design` | `/mala-pata-art` for a VISUAL design; an architecture/flow design is authored to a declared design `.md` (grounded in `/mala-pata-standards` when one applies) | the design artifact + a human signed off | `[file]` |
| `research` | `/mala-pata-research` | the research doc with findings filled | `[finding]` |
| `spike` | `/mala-pata-research --spike` | a filled `## Finding`, re-entered via triage | `[finding]` |
| `ops` | NO skill — human runs it; the phase carries `Verify:` / `Status:` / `Evidence:` | human attestation | `[attested]` |

## Open executors (resolve per-kind, never block the whole feature)

`ideation` and `design` for the NON-visual cases have no dedicated authoring skill yet — they currently
degrade to "author to a declared `.md`". Whether each gets its own skill (e.g. an ideation lane) or keeps
reusing `/mala-pata-art` (visual) + a generic doc flow is an open per-kind decision, resolved one at a
time via a `spike` — it never blocks the kinds that already have an executor.

## Rules

1. **Reuse-first.** Every kind except the open ones maps to a skill that ALREADY exists; no new executor
   is built unless a kind genuinely has none.
2. **Code is the default and is unchanged.** A `code` request routes exactly as before (the lane gate).
3. **A non-code kind is NEVER proven by git.** Its provenance (`[file]` / `[finding]` / `[attested]`) is
   what the radars read; "no git → pending" on a non-code kind is a defect.
4. **On a kind tie, triage asks ONE question.** It never guesses a non-code route over a code default
   without a signal.
