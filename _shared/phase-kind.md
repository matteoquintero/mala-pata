# Deliverable kind (phase kind) — mala-pata single source of truth

Canonical for a work unit's **kind** — the NATURE of what it PRODUCES, orthogonal to its **route**
(`shot` / `organic` / `loop`). The route says HOW it is executed; the kind says WHAT it produces and
HOW its completion is PROVEN. Born as a roadmap-phase field (`code`/`ops`/`spike`); it is now the
suite-wide **deliverable kind** that `/mala-pata-triage` routes by, that `/mala-pata-research` carries in
its handoff, and that the radars prove completion by. A skill that reads or writes a kind applies THIS
verbatim (consumers: `/mala-pata-triage`, `/mala-pata-research`, `/mala-pata-roadmap`,
`/mala-pata-roadmap-radar`, `/mala-pata-domain-radar`, `/mala-pata-roadmap-orchestrate(-start)`).

> **Mala Pata's finality is NOT only code.** Code is ONE kind. A research, a document, an ideation, a
> design, an operational step — each is a valid deliverable with its own executor and its own proof. A
> whole roadmap may contain zero code phases.

## The kinds (frozen — code | doc | ideation | design | research | spike | ops)

| Kind | What it produces | How "done" is proven | Radar provenance |
|---|---|---|---|
| `code` | a code change that ships through a lane | **git reality** — merge / PR / slug commit (the `Mala-Pata-Phase` trailer) | `[git]` |
| `doc` | a DOCUMENT deliverable — a manual, report, guide, spec write-up (`.md`, rendered to `.pdf` if asked) | the **artifact file** exists where declared + a human read it | `[file]` |
| `ideation` | DIVERGING exploration — options / concepts / directions for WHAT to do, no commitment to one | the **ideation artifact** (the options doc) + a human picked / signed off | `[file]` |
| `design` | CONVERGING spec — the SHAPE of a thing (a UI, an architecture, a flow), decided | the **design artifact** (the design doc / spec) + a human signed off | `[file]` |
| `research` | an INVESTIGATION producing evidence / findings that help meet an objective | the **research doc** with its findings filled (deliverable in itself) | `[finding]` |
| `spike` | a read-only PROBE of a BROAD unknown (`/mala-pata-research --spike`); it RE-ENTERS triage and BLOCKS its dependents until the finding lands | a **finding** doc with a filled `## Finding`, RE-ENTERED via `/mala-pata-triage` | `[finding]` |
| `ops` | an operational step with no code diff (provision, deploy, config, a manual env action) | **human attestation** — `Verify:` (URL / command / health) · `Status:` pending\|done · `Evidence:`; git cannot see it | `[attested]` |

## The rule

1. **Kind is orthogonal to route.** A `code` phase may be a `shot`, `organic` or `loop`; a `research`
   or `spike` phase runs as research, not a lane; a `doc` / `ideation` / `design` phase runs as its
   authoring executor; an `ops` phase has no lane at all. Never conflate the kind column with the route.
2. **The kind decides how completion is read.** A radar proves a `code` phase from git; a `doc` /
   `ideation` / `design` phase from its **artifact file + human sign-off** (`[file]`); a `research` /
   `spike` phase from the **finding doc** (`[finding]`); an `ops` phase from the human `Verify/Status/
   Evidence` block (`[attested]`). Reading any NON-`code` kind as "no git evidence → pending" is a
   defect — only `code` is proven by git.
3. **`spike` is special and stays first-class.** It never lands as code; its deliverable is the finding;
   its re-entry is triage; it **BLOCKS its dependents** until the finding lands. A `spike` marked
   `✓ done` means the finding is written AND re-entered, not that anything shipped. Roadmaps keep
   producing `spike` phases — they are how a broad unknown is resolved before the dependent work routes.
4. **`research` vs `spike` vs `doc`.** `research` is an investigation that is the deliverable itself (it
   answers an objective); `spike` is a BOUNDED probe whose only job is to unblock a decision (exit
   criterion + re-entry + blocks dependents); `doc` is a document whose value is the document (a manual,
   a report), not primarily the investigation. Pick by intent, not by the medium (all three are often
   markdown).
5. **Default is `code`.** When a unit names no kind, it is `code`. Every non-`code` kind is declared
   explicitly because it changes the executor AND how the unit is proven.
