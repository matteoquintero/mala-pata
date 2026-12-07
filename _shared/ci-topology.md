# CI topology & local resource governor — mala-pata single source of truth

> **Re-read on apply (stale-context guard).** This is a PROCESS canonical — no output signature a hook
> can check — so the guard is explicit: at the moment you APPLY this rule (pace a launch, acquire a slot,
> read a load reading), re-read THIS file from disk (it is a live symlink; it may have changed) and apply
> the on-disk version — it wins over any stale copy you hold.

Canonical for two concerns the orchestrator must NOT conflate, and must NOT bake to one project's shape:

- **(A) Protect the HOST it runs on** — never melt the dev machine with too many concurrent heavy local
  operations (test suites, builds, dev servers). This is **UNIVERSAL — true for ANY CI setup**.
- **(B) CI-topology coupling** — whether local load affects CI depends on WHERE the runners run. The
  orchestrator **READS** that from a declared field (`project-policy.md` → `ci`), it NEVER assumes it.

mala-pata works for **any way of doing CI** (cloud, self-hosted, none) because the topology is declared,
not hardcoded. The suite ships no assumption that CI runs on the same machine as the agent.

## Declared fields (from `project-policy.md` → `ci`)

| Field | Values | Default when absent |
|---|---|---|
| `runners` | `cloud` \| `self-hosted-local` \| `self-hosted-remote` | `cloud` (safest: host-hygiene only; a self-hosted setup MUST declare it to get CI coupling) |
| `local_suite` | `full` \| `focused` \| `none` | `full` |
| `local_heavy_slots` | integer ≥ 1 | `2` |
| `cpu_idle_floor` | percent | `20` |

## (A) Local resource governor — UNIVERSAL (every topology)

A **machine-wide counting semaphore** caps concurrent HEAVY local operations (a full suite, a build, a
dev server) across ALL tabs AND all sessions on the host — not per wave, not per session. `N =
local_heavy_slots`. It is built on the atomic `mkdir` lock of `platform.md` (`<local-sem-acquire>` /
`<local-sem-release>`): a heavy local op acquires a slot first and releases it after; when no slot is
free it waits (bounded) or runs the lighter path. This protects the dev machine in cloud setups too.

## (B) Topology coupling — READ it, never assume it

The declared `runners` decides whether local load is also a CI concern:

| `runners` | Behavior |
|---|---|
| `cloud` | local load is INDEPENDENT of CI. The semaphore is pure host hygiene. **No CPU gate** on tab-opening. |
| `self-hosted-local` | runners share THIS machine → local load DIRECTLY degrades CI. Be conservative: the semaphore **plus** gate opening the next tab on `<cpu-idle> ≥ cpu_idle_floor`. |
| `self-hosted-remote` | runners live elsewhere → semaphore as host hygiene; no CI coupling, no CPU gate. |

## Metric: CPU idle %, NEVER load average

The saturation signal is **CPU idle %** (`platform.md` `<cpu-idle>`), never the 1/5/15-min load average.
On high-core / high-thread machines load average badly misreads saturation — a real reading on a 16-core
box showed load `123` at `54%` CPU idle, 42 GB free, 0 swap; a loadavg gate would block tabs while half
the CPU sits idle. Load average, if read at all, is informational only and never a gate.

## Measurement marker

At each tab launch, emit one line into the tab prompt / PR body: `governor: slot <i>/<N> · cpu-idle <X>%`
so a CI ledger can correlate concurrent heavy local work against CI outcomes (was the governor active?).

## Fail-open (never wedge)

Any failure to read load, acquire a slot, or parse the declared fields → **proceed without the gate**,
warn in one line. The governor paces work; it must never block delivery or deadlock a wave. A slot held
by a dead pid is reclaimed by the `<lock-stale?>` TTL/dead-pid rule of `platform.md`.

## What this canonical does NOT decide

- HOW MUCH a lane tests locally (`local_suite`) is the lane's test-discipline, read here but owned by
  `organic-start` / `loop-start`; this file only exposes the field and the semaphore they acquire.
- Whether a CI failure is load-noise vs a real failure, and any rerun policy, belong to the CI-watch side
  (steward / ship / the project's CI), not to the orchestrator.
