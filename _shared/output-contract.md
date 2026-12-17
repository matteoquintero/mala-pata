# Canonical output contract (tables-only / no-narrative) — single source of truth

Apply this verbatim wherever a skill references it. A skill's DELIVERABLE (its status / result / close block) is a fixed set of TABLES and labeled blocks — NOT narrative prose. Reasoning happens internally and is NEVER emitted.

## Scope — ONLY the mala-pata deliverable, NEVER everything

This contract governs ONLY the designated DELIVERABLE a mala-pata skill emits — the fixed status / result / close block that the skill explicitly defines. It is a property of **that block**, not of the agent. Everything else is **normal prose and is EXEMPT**:

- ordinary conversation, an explanation, a recommendation, a recap the user asked for;
- a clarifying question, or any back-and-forth before/after the deliverable;
- an **interactive blocking human gate / choice prompt** — it follows the **Lossless Blocking Prompts** rule (the orchestrator instructions in CLAUDE.md), NOT this contract.

When a skill is NOT emitting its deliverable (it is asking, explaining, or gating), answer in normal prose — do NOT force tables. For a blocking gate specifically: the question stem and its prose stay prose; the **option matrix MAY be a table**, but a single prose line (a preview, a next-step pointer, a mandated question) is **NEVER wrapped in a one-row table** (e.g. a `| Next | Question 2 |` row is banned — emit it as a plain line).

## What may be emitted
- **Pipe tables** — a GFM Markdown **pipe table** (columns delimited by `|`, a `|---|` separator row), never fenced; one ROW per item, one line per cell. "pipe table" is the term for this format; use it instead of "table".
- **Fixed labeled blocks** — the exact banner / BLUF / legend / footer lines the skill defines, verbatim.
- **At most ONE BLUF / decision line** of prose (a verdict, a bottom-line), plus any question the skill EXPLICITLY mandates. Nothing else is prose.
- **Status glyphs** — any status / verdict token that leads a cell or a legend follows `_shared/mala-pata-verdict-glyphs.md` (the frozen glyph→meaning lexicon `✓ ◐ ○ ✗ ∅ ?`); the skill keeps its own context word, the glyph is canonical.

## Banned shapes (never emit)
- **Narrative paragraphs** — any free-flowing prose that recaps, explains, contextualizes, or editorializes ("Four of the five phases are already in development…", "I mentioned it as an option…", "Let me explain…"). The deliverable has none.
- **Preamble / trailing commentary** — NOTHING before the first block and NOTHING after the last. No "Here's the status:", no closing remark, no "¿arranco?".
- **The per-item stacked block** — one label per line (`#: 1` / `Field:` / `Field:` …), items split by `---` rules. Items ALWAYS go in table ROWS (one row per item, one line per cell). This stacked shape is the single most common defect; it is never acceptable.

## The two enforcement mechanisms (both mandatory)
1. **Fill-in template.** The skill gives the EXACT skeleton to fill. Reason internally FIRST, then emit ONLY the filled skeleton and stop. The template leaves no room to narrate — do not add any line it does not define.
2. **Pre-emit self-check — ONLY inside the deliverable block.** This check runs ONLY over the skill's DELIVERABLE (per the Scope above); it NEVER runs over ordinary chat, a clarifying question, or a blocking gate. Before emitting the deliverable, scan the deliverable block line by line. Any line in it that is NOT (a) a table row / header, (b) one of the skill's fixed labeled-block lines, or (c) the single allowed BLUF line / a mandated question is NARRATIVE → rewrite it into the table, or delete it. Emit only after the deliverable passes this check.

This contract is mechanically checkable: a line is a table row, a known block line, or the single BLUF — otherwise it is narrative and must not ship. The self-check is the gate; no narrative passes it.
