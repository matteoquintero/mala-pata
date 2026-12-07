#!/usr/bin/env bash
# install.sh — install the mala-pata suite from this repo (macOS + Linux/Ubuntu).
#
# What it does (idempotent — safe to re-run):
#   1. Checks requirements (required: git, rsync, python3; recommended: the engine and tools).
#   2. Copies the suite to the LIVE source dir ~/.agent-skills/ (the path the skills and the
#      mala-pata-sdd-* subagents reference). An existing skill there is KEPT unless --update.
#   3. Symlinks each skill into every detected agent skill root (Claude Code, Codex).
#   4. Symlinks the mala-pata-sdd-* subagents into ~/.claude/agents/.
#   5. Deploys the _shared rules (prefixed symlinks) via _shared/deploy-shared.sh.
#   6. Installs the hooks to ~/.mala-pata/bin/ and wires them into ~/.claude/settings.json
#      (Stop: output-lint · PreToolUse(Bash): fs-guard), with a backup, unless --no-hooks.
#   7. Assembles the mala-pata-owned blocks into the agents' GLOBAL config (CLAUDE.md /
#      AGENTS.md) via bin/mala-pata-assembler.py — idempotent, backed up, survives gentle
#      sync (our markers live outside gentle's), unless --no-assembler.
#
# Usage:
#   ./install.sh                 install (keeps existing skills in ~/.agent-skills)
#   ./install.sh --update        overwrite ~/.agent-skills from this repo (after a git pull)
#   ./install.sh --no-hooks      skip step 6
#   ./install.sh --no-assembler  skip step 7 (do not touch global CLAUDE.md / AGENTS.md)
# Env overrides:
#   MALA_PATA_CODEX_SKILLS     Codex skill root (default ~/.codex/skills)
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
SRC="$HOME/.agent-skills"
CLAUDE_ROOT="$HOME/.claude/skills"
CODEX_ROOT="${MALA_PATA_CODEX_SKILLS:-$HOME/.codex/skills}"
UPDATE=0
HOOKS=1
ASSEMBLER=1

for arg in "$@"; do
  case "$arg" in
    --update) UPDATE=1 ;;
    --no-hooks) HOOKS=0 ;;
    --no-assembler) ASSEMBLER=0 ;;
    -h|--help) sed -n '2,24p' "$0"; exit 0 ;;
    *) echo "error: unknown option: $arg (see --help)" >&2; exit 1 ;;
  esac
done

say()  { printf '%s\n' "$*"; }
warn() { printf 'warn: %s\n' "$*" >&2; }

# --- 1. platform + requirements ------------------------------------------------------------
case "$(uname -s)" in
  Darwin) OS=macOS ;;
  Linux)  OS=Linux ;;
  *) echo "error: unsupported platform $(uname -s) (macOS and Linux only)" >&2; exit 1 ;;
esac
say "platform: $OS"

missing=0
for tool in git rsync python3; do
  command -v "$tool" >/dev/null 2>&1 || { echo "error: required tool missing: $tool" >&2; missing=1; }
done
[ "$missing" -eq 0 ] || exit 1

if ! python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)'; then
  warn "python3 $(python3 -c 'import platform; print(platform.python_version())') < 3.11: no tomllib (the Warp wave launch needs it, or: pip install tomli)"
fi
for tool in gentle-ai engram codegraph serena gh; do
  command -v "$tool" >/dev/null 2>&1 || warn "recommended tool not found: $tool (see README → Requisitos)"
done

# --- 2. copy the suite to the live source dir ----------------------------------------------
# Units = every mala-pata-* dir with a SKILL.md or agent.md, plus mala-pata-sdd-_shared and _shared.
units=()
for d in "$REPO"/mala-pata-*/; do
  d="${d%/}"; name="$(basename "$d")"
  if [ -f "$d/SKILL.md" ] || [ -f "$d/agent.md" ] || [ "$name" = "mala-pata-sdd-_shared" ]; then
    units+=("$name")
  fi
done
units+=("_shared")

mkdir -p "$SRC"
if [ "$(cd "$SRC" && pwd -P)" = "$REPO" ]; then
  say "source: repo IS $SRC — nothing to copy"
else
  copied=0; updated=0; kept=0
  for name in "${units[@]}"; do
    if [ ! -e "$SRC/$name" ]; then
      rsync -a "$REPO/$name/" "$SRC/$name/"; copied=$((copied + 1))
    elif [ "$UPDATE" -eq 1 ]; then
      rsync -a --delete "$REPO/$name/" "$SRC/$name/"; updated=$((updated + 1))
    else
      kept=$((kept + 1))
    fi
  done
  say "source $SRC: $copied copied · $updated updated · $kept kept (use --update to overwrite)"
fi

# --- 3. link skills into each agent root ---------------------------------------------------
# Skills = units with a SKILL.md, except the mala-pata-sdd-* phases (they run as subagents),
# which keep only mala-pata-sdd-preview as a skill.
skills=()
for name in "${units[@]}"; do
  [ -f "$SRC/$name/SKILL.md" ] || continue
  case "$name" in
    mala-pata-sdd-preview) skills+=("$name") ;;
    mala-pata-sdd-*) ;;
    *) skills+=("$name") ;;
  esac
done

roots=()
if [ -d "$HOME/.claude" ] || command -v claude >/dev/null 2>&1; then roots+=("$CLAUDE_ROOT"); fi
if [ -d "$HOME/.codex" ] || command -v codex >/dev/null 2>&1; then roots+=("$CODEX_ROOT"); fi
if [ "${#roots[@]}" -eq 0 ]; then
  echo "error: neither Claude Code (~/.claude) nor Codex (~/.codex) found — install one first" >&2
  exit 1
fi

for root in "${roots[@]}"; do
  mkdir -p "$root"
  linked=0; skipped=0
  for name in "${skills[@]}"; do
    target="$root/$name"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
      warn "$target is a real directory, not a link — left untouched"; skipped=$((skipped + 1)); continue
    fi
    ln -sfn "$SRC/$name" "$target"; linked=$((linked + 1))
  done
  say "skills -> $root: $linked linked · $skipped skipped"
done

# --- 4. link the sdd subagents (Claude Code) -----------------------------------------------
if [ -d "$HOME/.claude" ] || command -v claude >/dev/null 2>&1; then
  mkdir -p "$HOME/.claude/agents"
  n=0
  for f in "$SRC"/mala-pata-sdd-*/agent.md; do
    [ -f "$f" ] || continue
    ln -sfn "$f" "$HOME/.claude/agents/$(basename "$(dirname "$f")").md"; n=$((n + 1))
  done
  say "subagents -> ~/.claude/agents: $n linked"
fi

# --- 5. deploy the _shared rules ----------------------------------------------------------
MALA_PATA_SHARED_SRC="$SRC/_shared" bash "$SRC/_shared/deploy-shared.sh" "${roots[@]}"

# --- 6. hooks (Claude Code) ---------------------------------------------------------------
if [ "$HOOKS" -eq 1 ] && [ -d "$HOME/.claude" ]; then
  mkdir -p "$HOME/.mala-pata/bin"
  cp "$REPO/bin/mala-pata-output-lint.py" "$REPO/bin/mala-pata-fs-guard.py" "$HOME/.mala-pata/bin/"
  python3 - "$HOME/.claude/settings.json" "$HOME/.mala-pata/bin" <<'PY'
import json, os, shutil, sys, time
path, bindir = sys.argv[1], sys.argv[2]
data = {}
if os.path.exists(path):
    with open(path) as fh:
        data = json.load(fh)
hooks = data.setdefault("hooks", {})
wanted = [
    ("Stop", None, f"python3 {bindir}/mala-pata-output-lint.py"),
    ("PreToolUse", "Bash", f"python3 {bindir}/mala-pata-fs-guard.py"),
]
added = []
for event, matcher, command in wanted:
    script = command.rsplit("/", 1)[-1]
    entries = hooks.setdefault(event, [])
    present = any(script in h.get("command", "") for e in entries for h in e.get("hooks", []))
    if present:
        continue
    entry = {"hooks": [{"type": "command", "command": command}]}
    if matcher:
        entry["matcher"] = matcher
    entries.append(entry)
    added.append(f"{event}:{script}")
if added:
    if os.path.exists(path):
        shutil.copy2(path, f"{path}.bak-mala-pata-{int(time.time())}")
    with open(path, "w") as fh:
        json.dump(data, fh, indent=2)
        fh.write("\n")
    print("hooks wired: " + ", ".join(added))
else:
    print("hooks: already wired")
PY
elif [ "$HOOKS" -eq 1 ]; then
  say "hooks: skipped (Claude Code not found)"
else
  say "hooks: skipped (--no-hooks)"
fi

# --- 7. assemble owned blocks into the agents' global config -------------------------------
if [ "$ASSEMBLER" -eq 1 ]; then
  python3 "$REPO/bin/mala-pata-assembler.py" || warn "assembler reported an issue (global config left as-is)"
else
  say "assembler: skipped (--no-assembler)"
fi

say "done. Verify: open Claude Code and type /mala-pata-triage"
