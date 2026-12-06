# 0004 — Skill size, granularity and rule format

**Status:** agreed

## Size
- `SKILL.md` body stays **under 500 lines** (Anthropic's guidance). There is no smaller fixed limit; keep it as short as clarity allows.
- The most important content goes **first**: standing rules, must-follow rules, routing table. After conversation compaction Claude Code re-attaches only the first ~5,000 tokens of each invoked skill (25,000 shared across skills).
- Reference files have **no line limit**. One topic per file; keep a file whole if a task would never need its first half without its second. Files over 100 lines start with a table of contents.
- References are linked **directly** from `SKILL.md`, never chained.
- Budget per task, not per file: a typical task should load roughly ≤ 12k tokens of our content. Check with `/doctor` and `/skill-doctor`.

## Granularity
One **core skill per product**, plus a **specialist skill** only when all four hold:
1. People ask for it as a job on its own.
2. Its trigger words do not overlap the core skill's.
3. It has enough of its own rules or steps to stand alone.
4. A trigger eval shows it loads when it should and not otherwise.

Specialists say "also apply the core skill" and never repeat its rules.

**Why:** every skill description sits in context on every turn and the listing is capped (≈1% of the context window); when it overflows, the least-used descriptions are dropped along with their trigger words. Many small, overlapping skills mis-trigger or vanish. Few, clearly separated skills trigger reliably while keeping per-task cost low.

## Always-on layer
No always-loaded knowledge skill. The ~10 standing rules and the bridge map live in each client project's `AGENTS.md` (loaded every session anyway) and are repeated briefly at the top of each core `SKILL.md`.

## Rule format
Rules state the standard plainly: a heading with the rule, the reason, and good/bad examples. **No rule IDs, no source or provenance lines, no "pending" markers** — the plugin is the standard, not a citation of where it came from. Microsoft's skills may be cited by file where we deliberately differ from them. Lint and hook checks may use internal codes that readers never see.

> **Amended by 0014 (5 Dec 2026):** skills now sit in area folders inside the plugin, and a reference file lives in the lowest folder that contains every skill using it (shared files in the plugin's top `reference/`).
