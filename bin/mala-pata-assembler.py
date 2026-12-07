#!/usr/bin/env python3
"""mala-pata-assembler — own mala-pata blocks in the agents' GLOBAL config, idempotently.

Injects / updates / removes mala-pata-owned blocks in each agent's global instruction
file, delimited by `<!-- mala-pata:NAME -->` … `<!-- /mala-pata:NAME -->` markers — the
same blockinfile convention gentle-ai uses (`<!-- gentle-ai:NAME -->`). Our blocks live
OUTSIDE gentle's markers, so `gentle-ai sync` preserves them verbatim (verified: gentle
replaces only what is between its own markers and leaves foreign content alone).

Design invariants:
- IDEMPOTENT: a block is written only when its content actually differs; re-running is a no-op.
- NON-DESTRUCTIVE: a timestamped backup is written before any change (like install.sh step 6);
  only content between OUR markers is ever touched — gentle's blocks and everything else stay.
- POINTERS, NOT COPIES: blocks are short pointers to the skills/canonicals (never a copy of, say,
  the model-policy table) — both anti-drift AND a hard size budget: the managed CLAUDE.md is already
  near Claude Code's ~40k-char load limit, so a big block could truncate the whole config.
- APPEND AT EOF: a new block is appended after all existing content (hence after gentle's blocks),
  never inserted inside another block.

Usage:
  mala-pata-assembler.py [--targets f1,f2,...] [--blocks-dir DIR] [--remove] [--check] [--quiet]
Defaults: targets = the existing ones of ~/.claude/CLAUDE.md, ~/.codex/AGENTS.md, ~/AGENTS.md;
          blocks-dir = <this script dir>/assembler-blocks (one *.md per block, name = file stem).
Exit: 0 ok (or --check clean) · 1 --check found drift · 2 error.
"""
import os
import re
import sys
import time

HOME = os.path.expanduser("~")
DEFAULT_TARGETS = [
    os.path.join(HOME, ".claude", "CLAUDE.md"),
    os.path.join(HOME, ".codex", "AGENTS.md"),
    os.path.join(HOME, "AGENTS.md"),
]
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
DEFAULT_BLOCKS_DIR = os.path.join(SCRIPT_DIR, "assembler-blocks")
BLOCK_BUDGET = 6000  # chars — OUR total block footprint; keep blocks minimal pointers (the managed
                     # config is already large; our contribution is what we control)


def markers(name):
    return f"<!-- mala-pata:{name} -->", f"<!-- /mala-pata:{name} -->"


def block_re(name):
    o, c = markers(name)
    # the whole block incl. markers and the blank line(s) around it
    return re.compile(r"\n*" + re.escape(o) + r".*?" + re.escape(c) + r"\n*", re.DOTALL)


def wrapped(name, body):
    o, c = markers(name)
    return f"{o}\n{body.strip()}\n{c}"


def upsert(text, name, body):
    """Return text with the named block set to body (replace in place, else append at EOF)."""
    o, _ = markers(name)
    blk = wrapped(name, body)
    if o in text:
        new = block_re(name).sub("\n\n" + blk + "\n", text, count=1)
    else:
        new = text.rstrip() + "\n\n" + blk + "\n"
    # collapse any run of 3+ newlines the edit may have produced
    return re.sub(r"\n{3,}", "\n\n", new)


def remove(text, name):
    o, _ = markers(name)
    if o not in text:
        return text
    return re.sub(r"\n{3,}", "\n\n", block_re(name).sub("\n\n", text)).rstrip() + "\n"


def load_blocks(blocks_dir):
    if not os.path.isdir(blocks_dir):
        sys.exit(f"error: blocks dir not found: {blocks_dir}")
    blocks = []
    for fn in sorted(os.listdir(blocks_dir)):
        if fn.endswith(".md"):
            with open(os.path.join(blocks_dir, fn), encoding="utf-8") as fh:
                blocks.append((fn[:-3], fh.read()))
    if not blocks:
        sys.exit(f"error: no *.md blocks in {blocks_dir}")
    return blocks


def main(argv):
    targets, blocks_dir = None, DEFAULT_BLOCKS_DIR
    do_remove = "--remove" in argv
    check = "--check" in argv
    quiet = "--quiet" in argv
    if "--targets" in argv:
        targets = [os.path.expanduser(p) for p in argv[argv.index("--targets") + 1].split(",")]
    if "--blocks-dir" in argv:
        blocks_dir = argv[argv.index("--blocks-dir") + 1]
    if targets is None:
        targets = [t for t in DEFAULT_TARGETS if os.path.exists(t)]
    if not targets:
        sys.exit("error: no target config file found (none of the defaults exist)")

    blocks = load_blocks(blocks_dir)
    footprint = sum(len(wrapped(n, b)) for n, b in blocks)
    if not do_remove and not check and footprint > BLOCK_BUDGET:
        print(f"warn: mala-pata blocks total {footprint} chars (> {BLOCK_BUDGET} budget) — keep them "
              f"minimal pointers, not copies", file=sys.stderr)
    drift = False

    for target in targets:
        if not os.path.exists(target):
            print(f"skip (absent): {target}", file=sys.stderr)
            continue
        with open(target, encoding="utf-8") as fh:
            orig = fh.read()
        new = orig
        for name, body in blocks:
            new = remove(new, name) if do_remove else upsert(new, name, body)
        if new == orig:
            if not quiet:
                print(f"ok (unchanged): {target}")
            continue
        drift = True
        if check:
            print(f"DRIFT: {target} would change", file=sys.stderr)
            continue
        bak = f"{target}.bak-mala-pata-{int(time.time())}"
        with open(bak, "w", encoding="utf-8") as fh:
            fh.write(orig)
        with open(target, "w", encoding="utf-8") as fh:
            fh.write(new)
        action = "removed from" if do_remove else "written to"
        print(f"{len(blocks)} block(s) {action} {target} (backup {os.path.basename(bak)})")

    if check:
        return 1 if drift else 0
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv[1:]))
    except SystemExit:
        raise
    except Exception as e:  # never half-write; a crash leaves the backup + original intact
        print(f"assembler error: {e}", file=sys.stderr)
        sys.exit(2)
