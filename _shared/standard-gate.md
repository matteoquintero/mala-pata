# Canonical standard-gate rule (BLOCKING entry gate) — single source of truth

Apply this verbatim wherever an EXECUTION lane (`/mala-pata-shot`, `/mala-pata-organic-start`, `/mala-pata-loop-start`) references it. It is the blocking, DoR-style **entry gate** a lane runs BEFORE the work — the conformance-check TWIN of the advisory `_shared/mala-pata-standard-grounding.md`. The advisory stays a nudge for the authoring skills (`art` / `research` / `triage` / `roadmap` / `walkthrough`); THIS is the only place a lane BLOCKS. It is the "separate, deliberate change" the advisory itself names — it does not redefine or replace the advisory, it depends on it for WHERE the standard lives.

## The posture — a gate, not a nudge

Before building, the lane answers ONE question: **does this work touch a surface a captured standard governs, and is that standard in place?** It is a Definition-of-Ready check, never a Definition-of-Done audit.

### 1. Surface detection — when the gate applies

A captured standard governs the work when it produces or changes a **visual or interaction/layout convention** — exactly the scope `/mala-pata-standards` captures (v1: visual + interaction/layout; structural/code conventions are a NAMED FUTURE layer, NOT yet in scope — do not gate on them). Work with no such surface (pure logic, data, config, ops, a refactor with no user-facing shape) has NO governed surface → verdict `n/a`. When in doubt whether a surface is governed, treat it as governed and let the `missing` path's icebox option capture it cheaply — never silently skip.

### 2. The three verdicts

Resolve the standard under `mala-pata/standards/` per `_shared/mala-pata-standard-grounding.md` (two-level structure via the root `_index.md`, flat fallback; `approved` rules ONLY). Then exactly one verdict:

- **`grounded`** — an `approved` standard covers the surface → conform/ground the work to it before proceeding. Proceed.
- **`missing`** — the surface has a convention but NO `approved` standard covers it → **STOP** and offer the human EXACTLY two paths (never a third, never a silent skip):
  - **create** the standard now via `/mala-pata-standards` (approve-each-rule; heavy, synchronous), OR
  - **freeze** the gap as a cube via `/mala-pata-icebox` at the standards-gap home (§4).

  After the choice, **proceed with the work now** — the gap is tracked either way (an `approved` standard, or an iceboxed cube). The human MAY instead defer the work itself; the default is proceed-now. **Never auto-create a standard** (standards cannot be orchestrated without a human) and **never let a new de-facto convention slip in unreviewed** — admitting a new convention is `/mala-pata-triage`'s new-standard permission gate, not this gate's call.
- **`n/a`** — no governed surface (§1) → record `n/a — no standard applies` and proceed. This verdict is what keeps a standard-less project from being paralyzed by the gate.

### 3. Minimal by construction — entry, never exit

This gate is a DoR check (*can we start?*): is a standard covered, created, or iceboxed. It **NEVER** re-runs exit/DoD checks — tests, CI, a full conformance audit — those belong to the lane's close. A *stringent* entry gate "distracts teams from the goal"; this one answers only the single question above and nothing more.

### 4. The standards-gap home (fixed icebox convention)

A `missing` cube goes to a FIXED icebox so it is always findable: slug **`standards-gaps`**, `domain:` = the lane's `domain` (the project's domain). One cube per missing standard; its DoD is `capture the <surface> standard via /mala-pata-standards`. This fixed home is what lets `/mala-pata-icebox-defrost`, `/mala-pata-icebox-radar` and `/mala-pata-domain-radar` surface parked standard-gaps later instead of letting them rot.

### 5. The verdict line (for the start table + the marker)

The lane prints, in its START status table, exactly one line:

`standard-gate: <grounded | missing→created | missing→iceboxed | n/a> · <standard ref / cube slug / "—">`

An orchestrated lane ALSO writes this verdict to the phase-status marker (`_shared/mala-pata-phase-status.md`, `gate` field) so the central merge gate sees the gate outcome, not only the standalone run.

## When NOT to gate

Read-only work (investigation, explanation, review, audit, comparison) produces no artifact → no gate. The authoring skills that only PREFER the standard (`art` / `research` / `triage` / `roadmap` / `walkthrough`) keep the advisory `_shared/mala-pata-standard-grounding.md` and do NOT block here — the blocking gate lives only in the three execution lanes.
