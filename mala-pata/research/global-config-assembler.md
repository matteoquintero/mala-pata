---
idea_slug: global-config-assembler
project: mala-pata-skills
domain: mala-pata-suite
roadmap: none
verdict: PROCEED
created_at: 2026-12-07T13:07:40-0500
next: triage
size_signal: one-unit
kind: research
---
# Research: mala-pata assembler (owned managed blocks in global agent config)

## Verdict: PROCEED
The mechanism is well-established (marker-delimited managed blocks) and the suite already owns the exact idempotent-edit pattern (`install.sh` step 6 edits `settings.json`); the only real unknown — whether `gentle-ai sync` preserves foreign blocks — is a bounded, verifiable spike, not a blocker.

## Raw idea (what you asked)
A "mala-pata assembler": our own mechanism to inject / update / remove mala-pata-owned blocks in the global agent config (`~/.claude/CLAUDE.md` for Claude, the Codex equivalent — which file?) via `<!-- mala-pata:... -->` markers, idempotent and surviving `gentle-ai` syncs, so our global pointers (SDD workflow pointer, the new model-policy/tiers table, routing/lanes) have a MANAGED home in global config, not only inside the skills.

## Discover

### How it's done today + limits (with sources)
The authoritative pattern for "a block a tool owns and keeps updated inside a file it does not fully own" is the **marker-delimited managed block** — Ansible's `blockinfile` is the canonical reference: a named BEGIN/END marker pair wraps the block; on re-run the tool locates its markers and replaces only what is between them (idempotent); each block needs its OWN unique marker to coexist with others; removal deletes everything between the markers inclusive. Sources (secondary tutorials; the authoritative check is docs.ansible.com/blockinfile): https://www.ansiblebyexample.com/articles/ansible-blockinfile-module-manage-text-blocks , https://www.ansiblepilot.com/articles/edit-multi-line-text-ansible-module-blockinfile . Same idiom as the universal `# >>> conda initialize >>>` / `# BEGIN ... # END managed by X` dotfile convention. Limit: a managed block only survives if the OTHER writer of the file does per-block replacement too (does not regenerate the whole file).

### What exists in the code (real anchoring)
- **gentle-ai's convention (to mirror):** `~/.claude/CLAUDE.md` is managed as named HTML-comment blocks `<!-- gentle-ai:<name> -->` … `<!-- /gentle-ai:<name> -->` (12 blocks: engram-protocol, persona, orchestrator, agent-routing [nests remote-authorization], codegraph-guidance, …). Exactly the blockinfile pattern. Our mirror: `<!-- mala-pata:<name> -->` … `<!-- /mala-pata:<name> -->`.
- **The idempotent-edit pattern already exists in the suite:** `install.sh` step 6 edits `~/.claude/settings.json` idempotently (read → check present → add if missing → timestamped backup → write) via a Python heredoc. The assembler is the SAME pattern applied to the markdown config files — reuse-first, not new infrastructure.
- **The Codex file (the unknown, resolved):** Codex's global instruction surface is **`~/.codex/AGENTS.md`** (111 KB, already carries 12 `gentle-ai:` blocks — the mirror of CLAUDE.md). `~/.codex/config.toml` also sets `model_instructions_file = ~/.codex/engram-instructions.md` (a separate Engram-only override), but the gentle-managed instruction blocks live in `~/.codex/AGENTS.md`. There is ALSO `~/AGENTS.md` (home-level, 8 `gentle-ai:` blocks) — a third managed surface.
- **Critical risk anchored:** `~/.claude/CLAUDE.md` is 640 lines and ends EXACTLY at the last gentle close-marker — the file is ENTIRELY gentle-managed blocks, zero content outside gentle markers (even the user's own "Co-Authored-By" / "Zero AI attribution" rules sit INSIDE gentle blocks). So whether a mala-pata block placed outside gentle markers survives `gentle-ai sync` depends on whether sync does per-block replacement (survives) or whole-file regeneration (clobbered). NOT yet verified.
- **No mala-pata blocks exist today:** `grep "mala-pata:"` on CLAUDE.md / both AGENTS.md → 0. The idea is unbuilt (confirmed) and our global pointers currently live ONLY in the skills, with no managed home.

### Jobs-to-be-done
As the suite owner, I need my global pointers (SDD workflow, model-policy/tiers, lane routing) to live in a MANAGED block in each agent's global config, so every orchestrator session reads them without loading a skill AND they survive `gentle-ai sync` — instead of being orphaned the moment gentle stopped managing our SDD guidance.

### Problem dimension (scope / frequency / severity — with evidence; mark what you asked)
- **Scope:** 2–3 global config surfaces (`~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, `~/AGENTS.md`) × N owned blocks (SDD pointer, model-policy, routing). [verified: the 3 files + their gentle-block counts].
- **Frequency:** every install/update of the suite, and after every `gentle-ai sync` (which is when the orphaning bites). [inferred from gentle's sync removing its own blocks].
- **Severity:** medium — not data loss, but our owned guidance silently disappears from global config on a gentle sync, so orchestrator sessions lose the pointers (model-policy, SDD workflow) with no error. [inferred].

### Problem vs proposed solution
| Piece | Class | Evidence | Provenance |
|---|---|---|---|
| Marker convention `<!-- mala-pata:NAME -->` | necessary | mirrors gentle's 12 blocks | [noted] |
| Idempotent inject/update | necessary | reuses install.sh step-6 pattern | [noted] |
| Remove/uninstall path | necessary | blockinfile removes between markers; symmetric to inject | [noted] |
| Target `~/.claude/CLAUDE.md` | necessary | Claude global config | [verified] |
| Target `~/.codex/AGENTS.md` (the "codex file") | necessary | 12 gentle blocks there | [verified] |
| Target `~/AGENTS.md` (home) | necessary (likely) | 8 gentle blocks there | [verified] |
| Survive `gentle-ai sync` | necessary — but APPROACH-DEPENDENT | depends on sync behavior (unverified) | [inferred] |
| Which blocks (SDD pointer, model-policy, routing) | necessary | the content to home | [noted] |
| Block CONTENT = pointer, not a copy | necessary (anti-drift) | model-policy canonical is the single source; copying it re-creates class-6 drift | [inferred] |
| A `/mala-pata-*` skill vs a script | derivable | install.sh is the natural host (a `bin/` script + a step) | [inferred] |

## Heilmeier Catechism
| # | Question | Answer | Provenance |
|---|---|---|---|
| 1 | What are you trying to do? | Keep a few mala-pata-owned blocks (pointers to our SDD/model-policy/routing) present in each agent's global config, re-applied idempotently and surviving gentle syncs. | [noted] |
| 2 | How is it done today + limits? | Marker-delimited managed blocks (Ansible blockinfile; gentle's own `<!-- gentle-ai:NAME -->`). Limit: survives only if the co-writer does per-block replacement. | [noted] |
| 3 | What is new / why will it work? | Nothing new to invent — mirror gentle's exact convention + reuse install.sh's idempotent-edit pattern. Works because the markers isolate our block from gentle's. | [noted] |
| 4 | Who cares / what difference? | The suite owner: orchestrator sessions get the model-policy / SDD pointers in global context without loading a skill, and they stop vanishing on gentle sync. | [assumed — confirm the priority] |
| 5 | Risks? | (a) gentle sync regenerates the whole file → our block dies; (b) clobbering a gentle block by a marker collision; (c) content drift if the block copies the model-policy instead of pointing to it; (d) 3 surfaces, not 2. | [noted] |
| 6 | Cost / time? | Small: one `bin/mala-pata-assembler.py` (inject/update/remove, backup, idempotent) + an install.sh step, IF gentle preserves foreign blocks. A spike settles that first. | [noted] |
| 7 | Exams of success (testable Done)? | Run assembler → the 3 files each carry the `<!-- mala-pata:* -->` block(s); re-run → no duplication, no gentle block touched; `--remove` → blocks gone, gentle intact; after a `gentle-ai sync` → our blocks still present (or a documented re-apply hook restores them). | [assumed — confirm] |

## Define — sharpened idea (draft for triage)
- **What:** an idempotent assembler that injects/updates/removes mala-pata-owned `<!-- mala-pata:NAME -->` blocks in `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, and `~/AGENTS.md`, mirroring gentle's marker convention, hosted in the suite installer.
- **Why:** give our global pointers (SDD workflow, model-policy/tiers, routing) a managed home that survives gentle syncs.
- **DoD-1:** Given a config file, When the assembler runs, Then each owned block appears exactly once between `<!-- mala-pata:NAME -->`/`<!-- /mala-pata:NAME -->`, no gentle block altered, with a timestamped backup.
- **DoD-2:** Given it already ran, When it runs again, Then the file is unchanged (idempotent) and updated content replaces only between our markers.
- **DoD-3:** Given `--remove`, When it runs, Then only our blocks are deleted (markers inclusive), gentle content intact.
- **DoD-4:** Given a block's content, Then it is a POINTER to the canonical (e.g. model-policy.md), never a copy (anti-drift).
- **Decisions already made:** mirror gentle's `<!-- x:NAME -->` convention; reuse install.sh's Python idempotent-edit pattern; host in the installer; target all 3 surfaces. **The PRIMARY block is an orchestration-awareness block** (human-confirmed objective): it makes the agent reading the global config understand that mala-pata is the ORCHESTRATION LAYER on top of gentle-ai — a front-door (`/mala-pata-triage`) routing to the lanes (`shot`/`organic`/`loop`/`roadmap`) that orchestrates work in SESSIONS/tabs by waves and drives gentle-ai underneath. This is DISTINCT from gentle's own blocks (gentle describes its own primitives; mala-pata describes the more-idempotent orchestration flow over them), so it never duplicates or collides with gentle content. model-policy and routing are SECONDARY blocks that hang off it. All blocks are POINTERS to the skills/canonicals, never copies (anti-drift).
- **Open decisions:** which SECONDARY blocks to home first (model-policy / routing / SDD pointer — human picks); the exact pointer wording of the primary awareness block.
- **Risk:** low-medium — edits global config files (backup + per-block markers contain the blast radius); the real risk is gentle-sync survival (spike).
- **Spike candidate → RESOLVED (see Spike finding):** `gentle-ai sync` preserves content OUTSIDE its markers verbatim (blockinfile semantics); a mala-pata block with its OWN markers SURVIVES sync. No re-apply hook needed.
- **Size signal:** one-unit (a `bin/` script + an installer step) — CONFIRMED by the spike.

## Spike finding (gentle-sync survival — RESOLVED)
- **Chosen approach:** blockinfile-style assembler with our own `<!-- mala-pata:NAME -->` markers placed OUTSIDE gentle's blocks. **It survives `gentle-ai sync`.** Evidence: gentle-ai's own release notes + issues — sync "regenerates the persona block and leaves content outside the markers alone; content outside the markers is preserved verbatim" (v1.26.1); sync replaces only what is BETWEEN each managed marker pair ([#5090](https://github.com/Gentleman-Programming/gentle-ai/issues/5090), [#2123](https://github.com/Gentleman-Programming/gentle-ai/issues/2123)). The `--dry-run --scope global` plan confirms sync acts on named managed components only (engram, skills, persona, gga, …), not a wholesale foreign-content rewrite. gentle 4.4.0.
- **Rejected option (with evidence):** a post-sync re-apply hook / sync-wrapper — NOT needed, since foreign content is preserved. Rejected.
- **NEW constraint the probe surfaced (changes an invariant):** the managed `CLAUDE.md` is ALREADY near/over Claude Code's **40k-character load limit** ([#4241](https://github.com/Gentleman-Programming/gentle-ai/issues/4241), [#5090](https://github.com/Gentleman-Programming/gentle-ai/issues/5090)). So our blocks MUST be MINIMAL pointers, never copies — this now doubles as a HARD size budget, not only an anti-drift preference. A big injected block could truncate the whole config.
- **Residual unknowns:** none blocking. gentle's inside-the-marker fingerprint-preservation request (#2123) does not affect us (we live outside gentle markers).
- **Effect on decomposition:** stays one-unit; adds the "minimal pointer, size-budget-aware" invariant to the build.

## Proposed additions (completeness sweep — what the objective needs, NOT requested)
Frame swept: process / tooling (an installer mechanism — swept for idempotency, removal, multi-surface, conflict, survival, failure/rollback, drift, discoverability)
| Addition | Why the objective needs it | Provenance |
|---|---|---|
| Third surface `~/AGENTS.md` (home) | the idea named CLAUDE.md + "the codex one" (two); there are actually three managed surfaces | [verified] |
| Remove/uninstall path | "manage" implies removal; blockinfile removes symmetrically; needed for clean uninstall | [verified] |
| Block content = pointer, not copy | copying the model-policy table into config re-creates class-6 drift the suite fights | [inferred] |
| Size budget — blocks MUST be minimal | managed CLAUDE.md is already near Claude Code's 40k-char load limit (gentle #4241/#5090); a big block could truncate the whole config | [verified] |
| Timestamped backup before edit | install.sh already backs up settings.json; same safety for the .md files | [verified] |
| Verify gentle-sync survival (the spike) | the whole premise is "survive gentle sync"; CLAUDE.md is 100% gentle blocks, so survival is unproven | [verified] |
| Collision guard vs gentle markers | a mala-pata marker must never sit inside/overlap a gentle block | [inferred] |

## DoR (hand-off gate): What ✓ · Why ✓ · DoD(s) ✓ (every requested rule covered) · Decisions ✓
Completeness: frame process/tooling · lenses swept 8 · missing 6 · forks 1 (spike candidates 1)

## Handoff
PROCEED → `/mala-pata-triage global-config-assembler` with the draft above. A spike candidate (gentle-sync survival) is attached; triage decides whether to spike first or route straight.

Structure: Heilmeier Catechism (DARPA) + Double Diamond (Design Council) + objective-completeness (gap analysis / MECE / ISO 25010) + spike (Cynefin / XP spike). Verdict / size-signal / Spike-candidates = house method.
