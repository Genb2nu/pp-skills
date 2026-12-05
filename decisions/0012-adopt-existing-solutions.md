# 0012 — Adopting existing solutions; the project's way wins

**Status:** agreed (3 Dec 2026).

## Decision
- A skill, `pp-adopt`, reads an existing solution (exported, or live when only a link is given) and records how its developers built it: canvas naming, design and colour scheme, coding patterns; flow naming, structure and error handling; Dataverse prefix, tables, choices and roles.
- **Inside an adopted project the project's way wins.** Our standards fill only what the project has no convention for. Every standards skill and `pp-canvas-build` read `docs/project-conventions.md` first when it exists.
- Adoption only reads and records: it never changes the app, flows or tables, never "fixes" the project to our standards, and never edits the plugin.
- It writes into the client project, each file only with the developer's agreement: `AGENTS.md` (values, *Design* rows, the precedence line), `docs/project-conventions.md` (conventions as rules for new work, with examples and how each compares with our standards), and an insight report `docs/pp-insights/adopt-<date>.md`.
- **The insight report closes the loop.** Developers can't change the plugin; they send the report to the plugin owner with any report. The owner harvests what is worth keeping, rewritten generically, with evals.
- Mixed or thinly evidenced conventions are asked about, never guessed.

## Why
Many projects exist before our standards and were built their own way. Applying our standards to them makes each project inconsistent. Recording the project's way keeps it consistent, and the differences and gaps tell us where our standards are missing or could learn from real projects.

## Later
A general insight command (summarise what went wrong or was learned in any session, for a report to the owner), once real reports show what it needs.
