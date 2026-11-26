# Objective completeness — mala-pata single source of truth

> **Re-read on apply (stale-context guard).** This is a PROCESS canonical — no output signature a hook can check — so the guard is explicit: at the moment you APPLY this rule, re-read THIS file from disk (it is a live symlink; it may have changed since it entered your context) and apply the on-disk version — it wins over any stale copy you hold.

Canonical rule for "what is MISSING for the objective to be fully reachable". Applied
VERBATIM by `mala-pata-research` (lightweight sweep) and `mala-pata-roadmap` (Step 1,
desired state). Neither skill restates the dimension list or the fork test; both point
here. This file is rule-only: verdict wiring and routing stay in the consuming skill.

## Pick the completeness FRAME first (by the objective's KIND) — MANDATORY before any sweep

The objective is NOT always a software feature. A sweep is only as good as the frame it runs,
so BEFORE sweeping, choose the completeness MODEL that matches what the objective IS, then sweep
THAT frame (same spirit as `/mala-pata-standards` decomposing an area by its discipline's recognized
internal model). Sweeping feature-lenses over a non-feature objective (e.g. a documentation ask) finds
nothing and silently collapses completeness to "whatever the human listed" — the exact failure this
step exists to prevent. Examples (OPEN — pick the fitting one, or name a better model for the kind):

- **Feature / behavior change** → the **Dimension sweep** below (the default frame for a feature).
- **Documentation / knowledge** → a documentation model: Diátaxis (tutorial / how-to / reference /
  explanation) + arc42 / C4 (context, containers, components, data model, runtime, decisions/ADRs,
  cross-cutting) + the sections the specific doc demands (an architecture doc, for instance: each table
  and its domain grouping, the business-rules/engine layer, the test strategy, the UI component catalog,
  the DB→UX flow).
- **Data / schema** → entities, relations, migrations/backfill, retention, ownership, invariants.
- **Process / runbook / operation** → preconditions, steps, expected output per step, failure/branch,
  rollback, escalation.
- **`<other>`** → name the kind and its recognized model; the list is explicitly OPEN.

The chosen frame's lenses are what you sweep for MISSING items in the rest of this file. "Lens" below
means a lens of the CHOSEN frame, not necessarily the feature list.

## Dimension sweep (the DEFAULT frame for a FEATURE objective — an OPEN list, prompts not a fixed schema)

For the restated objective, ask of each lens "what is MISSING for the objective to be
fully reachable?" Record ONLY items that are `MISSING` or `unknown`, each with provenance:
`verified` (against the code / an authoritative source) or `inferred`.

- **User-facing** — screens/states (empty, error, loading), copy, journey steps nobody named (Story-Map walk + jobs-to-be-done).
- **Data** — model changes, migrations/backfill, retention, ownership. When this **forks** the approach, the spike candidate is a **data-spike** (`_shared/mala-pata-spike-data.md`).
- **Access** — roles, permissions, tenancy, audit.
- **Integrations** — external systems, contracts, failure/retry behavior. When this **forks** the approach, the spike candidate is an **integration-spike** (`_shared/mala-pata-spike-integration.md`).
- **Edge cases** — concurrency, partial failure, legacy data, limits.
- **Non-functional** (ISO/IEC 25010 as the prompt vocabulary) — performance, security, reliability, compatibility, maintainability, usability.
- **Operations** — observability, config/flags, rollout, rollback, runbooks.
- **Infrastructure** — new provisioning or a capacity ceiling the objective would hit (only if it demands it). When this **forks** the approach, the spike candidate is an **infra-spike** (`_shared/mala-pata-spike-infra.md`). A fork on any lens without a profile runs the generic spike (see `_shared/mala-pata-spike-catalog.md`).
- **`<other>`** — the list is explicitly OPEN; add any lens the domain implies.

**No silent drop (MECE).** A lens judged irrelevant is recorded `n/a - <reason>`, NEVER
silently skipped.

## The fork test (the key idea)

For every MISSING/unknown item ask: **"does the answer change the decomposition (the
slices, their order, or their boundaries)?"**

- **No** → a detail. It is a normal open decision or a DoD line.
- **Yes** → an **approach-fork**. Count it and flag it:
  - ONE scoped fork inside a single unit (the options can be listed now) → a normal open decision (candidate loop).
  - A BROAD fork ("I do not know how to approach this part at all") → a **spike candidate**.

## Proportionality (so this never becomes a roadmap by accident)

- **Level 1 — adjacent-implied** (completes or directly implies what was asked) → goes into scope.
- **Level 2 — broad domain** (the rest of the domain's universe) → a compact "not covered" checklist; it does not inflate scope.
- Depth scales with the size of the problem and STOPS when the remaining unknowns cost more to research than to defer (risk-driven stopping).
