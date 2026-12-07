---
idea_slug: install-docs-ubuntu
project: mala-pata-skills
domain: mala-pata-suite
roadmap: none
verdict: PROCEED
created_at: 2026-12-07T10:19:28-0500
next: triage
size_signal: one-unit
---
# Research: install documentation for mala-pata (Ubuntu + macOS)

## Verdict: PROCEED
The README has no install section and there is no installer: today's install is an undocumented manual chain (source dir → per-agent symlinks → agent symlinks → `_shared` deploy → hook wiring) that only exists on the author's Mac. Every step is reconstructable from the live machine and every dependency has a verified Linux install path, so the gap is well defined.

## Raw idea (what you asked)
"The repository README must hold the essentials, above all how to install it (it is not there today). I will work on Ubuntu and need mala-pata to be installable there. Research everything we need." Follow-up: "help me reach the objective of having the documentation of how to install mala-pata with its dependencies."

## Discover

### How it's done today + limits (with sources)
- **Claude Code** loads user skills from `~/.claude/skills/<name>/SKILL.md` and follows symlinked skill dirs; user subagents from `~/.claude/agents/*.md`; hooks live under `"hooks"` in `~/.claude/settings.json` (`Stop` takes no matcher; `PreToolUse` matcher `Bash`). Linux install: `curl -fsSL https://claude.ai/install.sh | bash` (Ubuntu 20.04+, x64/ARM64). Sources: https://code.claude.com/docs/en/skills · https://code.claude.com/docs/en/sub-agents · https://code.claude.com/docs/en/hooks · https://code.claude.com/docs/en/setup
- **Codex CLI** documents the user skill scope as `$HOME/.agents/skills` (symlinks followed); `~/.codex/skills` is NOT documented. Install: `npm install -g @openai/codex` or `curl -fsSL https://chatgpt.com/codex/install.sh | sh`. Sources: https://learn.chatgpt.com/docs/build-skills · https://github.com/openai/codex
- **gentle-ai** (the engine): `curl -fsSL https://raw.githubusercontent.com/Gentleman-Programming/gentle-ai/main/scripts/install.sh | bash` (uses brew if present, else verified release tarball; linux/darwin × amd64/arm64). Release ships `linux_amd64`/`linux_arm64`. The install script does NOT install engram. Source: https://github.com/Gentleman-Programming/gentle-ai
- **engram**: `brew install gentleman-programming/tap/engram` or `engram_<v>_linux_{amd64,arm64}.tar.gz`. Source: https://github.com/Gentleman-Programming/engram/blob/main/docs/INSTALLATION.md
- **codegraph**: `npm i -g @colbymchenry/codegraph` (or its `install.sh`); NOT `@ashulab/codegraph` (same `init` verb, no `codegraph_explore`). Source: https://github.com/colbymchenry/codegraph
- **serena**: `uv tool install -p 3.13 serena-agent && serena setup claude-code`. Source: https://github.com/oraios/serena
- **Homebrew on Linux** (optional route): prerequisites `build-essential procps curl file git`. Source: https://docs.brew.sh/Homebrew-on-Linux
- **Warp on Linux**: `.deb` (x64/ARM64) sets up the apt repo; tab configs at `${XDG_DATA_HOME:-~/.local/share}/warp-terminal/tab_configs/`. Whether `warp://tab_config/` opens on Linux is NOT documented [unverified]. Source: https://docs.warp.dev/terminal/windows/tab-configs
- **Python**: Ubuntu 22.04 ships 3.10 (no `tomllib`); 24.04 ships 3.12. `_shared/platform.md` `<toml-check>` needs ≥3.11 or `tomli`. Source: https://packages.ubuntu.com/search?keywords=python3&exact=1

### What exists in the code (real anchoring)
- `README.md` (85 lines, Spanish): what/why/lanes/attribution/skill families/frameworks — **no install section, no requirements list**. [verified]
- **No top-level installer.** The live layout on the author's machine (verified):
  1. Source of truth = `~/.agent-skills/<skill>/` (real dirs); the repo is a MIRROR (`rsync` source → repo, per `mala-pata-skill` Phase 4). A fresh machine needs the inverse direction.
  2. Each `mala-pata-*` dir symlinked into `~/.claude/skills/` AND `~/.codex/skills/`.
  3. Each `mala-pata-sdd-*/agent.md` symlinked into `~/.claude/agents/mala-pata-sdd-*.md` (subagents).
  4. `_shared/deploy-shared.sh` links `_shared/*.md` as prefixed `mala-pata-<name>.md` symlinks into each skill root's `_shared/` (documented in `docs/shared-refs-and-sync.md`). Already OS-agnostic (bash, `ln -sf`).
  5. Hooks copied to `~/.mala-pata/bin/` and wired by hand in `~/.claude/settings.json`: `Stop` → `python3 ~/.mala-pata/bin/mala-pata-output-lint.py`; `PreToolUse(Bash)` → `python3 ~/.mala-pata/bin/mala-pata-fs-guard.py`. No script wires them.
  6. `notify/install.sh` exists (installs `mala-pata-notify` + wires CLIs) but the notifier is **macOS-only**: `afplay` + `/System/Library/Sounds` + a Mach-O overlay binary NOT in the repo (`notify/README.md:88`, `notify/mala-pata-notify:42,192`). On Linux it is a silent no-op.
- **Skill bodies are already portable**: OS commands go through `_shared/platform.md` primitives (`uname -s` → macOS / Linux column); a grep for hard-coded `/Users/` paths and macOS-only commands outside `platform.md`/`notify/` found none. Linux Warp rows are marked PROVISIONAL with a human probe. [verified]
- Tool requirements declared across SKILL.md files: mandatory `git` (24 skills), `gentle-ai`/`engram`/`codegraph`/`serena` (7–8), `gh` (4), `rsync`; recommended `engram` (24), `codegraph` (14), `serena` (7), `gh` (6). [verified by grep]
- Repo hygiene noticed: an empty stray dir at the root named with spaces (`mala-pata-walkthrough mala-pata-states …`, untracked); a root `research/` folder separate from `mala-pata/research/`. [verified]

### Jobs-to-be-done
As **the author moving to an Ubuntu machine (and any future adopter)**, I need **one documented, reproducible install path** so that **mala-pata runs there exactly as on the Mac without reverse-engineering symlinks and hooks from memory**.

### Problem dimension (scope / frequency / severity — with evidence; mark what you asked)
- **Scope**: the whole suite (51 skill dirs + 13 subagents + 33 `_shared` rules + 2 hooks) — nothing installs without it. [verified]
- **Frequency**: once per machine/agent; now imminent (Ubuntu). [asked]
- **Severity**: blocking — on a new machine mala-pata is unusable; a partial install fails silently (dangling `_shared` refs, as already happened on Codex per `docs/shared-refs-and-sync.md` History). [verified]

### Problem vs proposed solution
| Piece | Class | Evidence | Provenance |
|---|---|---|---|
| README "essentials" section | necessary | README has none | [verified] |
| Install instructions (Ubuntu) | necessary | no install section/script | [verified] |
| Dependency list with Linux install commands | necessary | requirements spread across 24+ SKILL.md | [verified] |
| Make skills Linux-compatible | already-exists | `_shared/platform.md` primitives, no OS leaks found | [verified] |
| `_shared` deploy | already-exists | `_shared/deploy-shared.sh` | [verified] |

## Heilmeier Catechism
| # | Question | Answer | Provenance |
|---|---|---|---|
| 1 | What are you trying to do? Explain it with no jargon. | Write down, in the README, how to install mala-pata and everything it needs, so it works on Ubuntu. | [asked] |
| 2 | How is it done today, and what are the limits of current practice? | By hand on one Mac; the steps live only in that machine's symlinks and settings. Not reproducible. | [noted] |
| 3 | What is new in your approach, and why do you think it will work? | Codify the already-observed live layout as ordered steps (+ optionally a script); every dependency has a verified Linux path. | [noted] |
| 4 | Who cares? If you succeed, what difference does it make? | The author (Ubuntu now) and any adopter; without it mala-pata does not run on a new machine. | [asked] |
| 5 | What are the risks? | Codex skill path mismatch (`~/.agents/skills` documented vs `~/.codex/skills` used); Warp URI on Linux unverified; Python 3.10 on 22.04; documenting the wrong source-of-truth direction (clone vs `~/.agent-skills`). | [noted] |
| 6 | How much will it cost / how long will it take? | Small: one README section + optionally an `install.sh`; hours, not days. | [inferred] |
| 7 | What are the intermediate and final exams of success? | On a fresh Ubuntu, following only the README, the `mala-pata-*` skills appear in Claude Code and `deploy-shared.sh` verifies with no MISSING. | [assumed — confirm] |

Assumption challenge: "skills need porting to work on Ubuntu" — FALSE per evidence; the skills are already portable via `platform.md`. The work is install documentation (+ wiring), not code porting.

## Define — sharpened idea (draft for triage)
- **What**: README gets an "Install" section (requirements + steps, Ubuntu and macOS) that reproduces the live layout; optionally a top-level idempotent `install.sh` that does the steps.
- **Why**: mala-pata is not installable on any machine other than the author's.
- **DoD(s)**:
  - DoD-1: Given the README, When a reader looks for install, Then it finds a requirements table (tool · required/recommended · Ubuntu install command · macOS command) covering git, rsync, python3 ≥3.11, gentle-ai, engram, codegraph, serena, gh, Claude Code / Codex, Warp (optional).
  - DoD-2: Given a fresh Ubuntu 24.04 with the requirements, When the reader follows the install steps, Then every `mala-pata-*` skill is present under `~/.claude/skills/`, the `mala-pata-sdd-*` subagents under `~/.claude/agents/`, and `_shared/deploy-shared.sh` exits 0 with no MISSING.
  - DoD-3: Given the hooks section, When followed, Then `settings.json` has the `Stop` output-lint and `PreToolUse(Bash)` fs-guard entries pointing to `~/.mala-pata/bin/`.
  - DoD-4: Given the README, Then it states what does NOT work on Linux (notify = macOS-only no-op; Warp tab URI provisional until the `platform.md` probe) and how to verify the install.
- **Decisions made**: skills need no porting; `deploy-shared.sh` is reused; requirements come from the authoritative sources above.
- **Open decisions**: (1) docs only vs docs + `install.sh`; (2) source-of-truth layout on a new machine — clone into `~/.agent-skills` vs clone elsewhere and symlink (affects the `mala-pata-skill` rsync flow); (3) Codex root: `~/.codex/skills` (current) vs `~/.agents/skills` (documented) — verify on Ubuntu.
- **Risk**: low — docs (+ an installer touching only `~/.claude`, `~/.codex`, `~/.mala-pata`); the settings.json edit is the only shared-config write.
- **Size signal**: one-unit.

## Proposed additions (completeness sweep — what the objective needs, NOT requested)
Frame swept: documentation (Diátaxis: tutorial / how-to / reference / explanation)
| Addition | Why the objective needs it | Provenance |
|---|---|---|
| Verify-install step (`deploy-shared.sh` verification + "skill visible in Claude Code") | an install doc without a check reproduces the Codex dangling-refs failure | [verified] |
| Uninstall / update steps (re-run deploy after `git pull`, remove symlinks) | install is not one-time: new `_shared` rules need a re-deploy | [verified] |
| Linux limitations note (notify macOS-only, Warp URI provisional, Python 3.10 on 22.04) | prevents silent "it doesn't work" on Ubuntu | [verified] |
| Hook wiring snippet (exact JSON for `Stop` + `PreToolUse`) | hooks are part of the suite's guarantees and have no installer | [verified] |
| Repo hygiene: remove the empty stray root dir; reconcile root `research/` vs `mala-pata/research/` | a clean clone is what an installer copies | [verified] |
| Codex path check on Ubuntu | documented path differs from the one in use | [verified mismatch, outcome unverified] |

## DoR (hand-off gate): What ✓ · Why ✓ · DoD(s) ✓ (every requested rule covered) · Decisions ✓
Completeness: frame documentation · lenses swept 4 · missing 6 · forks 0 (spike candidates 0)

## Handoff
`/mala-pata-triage install-docs-ubuntu` — with the draft above; open decisions (1)–(3) for triage.

Structure: Heilmeier Catechism (DARPA) + Double Diamond (Design Council) + objective-completeness (gap analysis / MECE / ISO 25010) + spike (Cynefin / XP spike). Verdict / size-signal / Left-OUT / Spike-candidates = house method.
