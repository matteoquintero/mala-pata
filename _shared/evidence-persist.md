# Persist walkthrough evidence — survive the worktree, before any cleanup (single source of truth)

A cycle's walkthrough evidence (`/mala-pata-walkthrough-start`: a screenshot per phase + `trace.zip`) is written **write-only into the worktree** at `<ABS-worktree>/mala-pata/walkthroughs/<slug>/evidence/`. The worktree is EPHEMERAL — the cycle's cleanup (`/mala-pata-loop-start` 4.5, `/mala-pata-organic-start` Step 7) and a wave orchestrator's central cleanup both run `git worktree remove`, which DELETES that folder. Evidence never moved out dies there. (Observed: an organic close reported "Trazas de Playwright · solo en disco, excluidas de git · se pierden al borrar el worktree".)

## Rule — move the evidence to the durable main-repo location at the smoke close

As the LAST action of the smoke gate (`/mala-pata-loop-start` 4.1-ter / `/mala-pata-organic-start` Step 7 smoke), once the evidence exists and the human confirmed (or a `delicacy: high` hand-off left it), MOVE it out of the ephemeral worktree into the MAIN repo (which no `git worktree remove` touches):

- **Source:** `<ABS-worktree>/mala-pata/walkthroughs/<slug>/evidence/`
- **Durable dest:** `<ABS-repo>/mala-pata/walkthroughs/<slug>/evidence/` — `<ABS-repo>` is the main repo root (the parent of `<ABS-repo>-worktrees/<change>`; the same main repo the wave orchestrator uses).

```bash
dst="<ABS-repo>/mala-pata/walkthroughs/<slug>/evidence"
rm -rf "$dst"; mkdir -p "$(dirname "$dst")"
mv "<ABS-worktree>/mala-pata/walkthroughs/<slug>/evidence" "$dst"
```

- It is a **LOCAL record — gitignored, never committed** (binaries; the human reviews it on disk, same spirit as `/mala-pata-walkthrough-start`'s "write-only, no commit"). Ensure the repo's `.gitignore` covers `mala-pata/walkthroughs/*/evidence/`; add that line if absent — the only committed side-effect the rule has, and only once per repo.
- **Move, do not copy** — a stale copy left in the worktree dies with it anyway; one durable copy, no duplication.
- **Idempotent on re-run:** a reopened smoke overwrites the durable folder with the latest run (the `rm -rf "$dst"` above).
- **Report the DURABLE path, never the worktree one:** every human-facing mention (smoke report, final-table `Evidence persisted` row, phase-status marker `evidence` field) uses `<ABS-repo>/mala-pata/walkthroughs/<slug>/evidence/` with the resolved `<opener> <durable>` line (platform primitive from `_shared/mala-pata-platform.md`).
- **Fail-loud:** if the move fails, STOP and report the source path — NEVER let the worktree be removed with evidence still inside it.

## Why the smoke close, not the cleanup step

The smoke always runs inside the phase, before it stops. A standalone run reaches its own cleanup (4.5 / Step 7) with the evidence already durable; an orchestrated phase stops at PR-ready (it does NOT clean up — the wave orchestrator does, later) with the evidence already durable AND its phase-status marker already carrying the durable path. One insertion point covers both — the orchestrators need no change, because by the time they remove the worktree the evidence is already out of it. A `delicacy: high` smoke the human ran, and a `∅ n/a` smoke that never produced evidence, simply have nothing to move — the step is a no-op, not a failure.
