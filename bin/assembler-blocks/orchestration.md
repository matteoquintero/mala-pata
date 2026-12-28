## Mala Pata — orchestration layer (idempotent, over gentle-ai)

Mala Pata is a suite of `/mala-pata-*` commands that ORCHESTRATE work and drive gentle-ai (and the dev tools) through sessions — a more idempotent flow layered ON TOP of gentle-ai, not a replacement. gentle-ai gives the primitives (ODD/SDD, review/RDD); mala-pata is the front-door and the wave orchestration over them.

- **Front-door / routing:** `/mala-pata-triage` routes any change to a lane — `shot` (trivial) · `organic` (specified) · `loop` (needs design) · `roadmap` (multi-unit). Pre-triage idea shaping: `/mala-pata-research`.
- **Wave orchestration:** `/mala-pata-{organic,roadmap}-orchestrate(-start)` run lanes in parallel session tabs, by waves, with a central merge gate and a load-aware governor.
- **QA / docs / meta:** `/mala-pata-{walkthrough,atlas,seed,standards,runbook,dossier,skill}` and the `*-radar` status skills.
- Full detail lives in the skills (`~/.agent-skills/mala-pata-*` / each `SKILL.md`), not here — this block is only a pointer.

**Contract — the `SKILL.md` is the source of truth; the baked-in protocol is only its engine.** When a request is a mala-pata lane — invoked as `/mala-pata-<name>` OR matched from plain language (Contextual Skill Loading) — READ `~/.agent-skills/mala-pata-<name>/SKILL.md` and run ITS phases, gates and close, before acting. The ODD/SDD protocol baked into this file is what the skill DRIVES; it never substitutes for the skill. Orchestrating the phases from that protocol or from memory — skipping the skill's worktree discipline, human gates, evidence persistence or final table — is a defect, not a shortcut. Cannot load the `SKILL.md`? STOP and say so; never improvise the lane.
