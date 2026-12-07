## Mala Pata — orchestration layer (idempotent, over gentle-ai)

Mala Pata is a suite of `/mala-pata-*` commands that ORCHESTRATE work and drive gentle-ai (and the dev tools) through sessions — a more idempotent flow layered ON TOP of gentle-ai, not a replacement. gentle-ai gives the primitives (ODD/SDD, review/RDD); mala-pata is the front-door and the wave orchestration over them.

- **Front-door / routing:** `/mala-pata-triage` routes any change to a lane — `shot` (trivial) · `organic` (specified) · `loop` (needs design) · `roadmap` (multi-unit). Pre-triage idea shaping: `/mala-pata-research`.
- **Wave orchestration:** `/mala-pata-{organic,roadmap}-orchestrate(-start)` run lanes in parallel session tabs, by waves, with a central merge gate and a load-aware governor.
- **QA / docs / meta:** `/mala-pata-{walkthrough,atlas,seed,standards,runbook,dossier,skill}` and the `*-radar` status skills.
- Full detail lives in the skills (`~/.agent-skills/mala-pata-*` / each `SKILL.md`), not here — this block is only a pointer.
