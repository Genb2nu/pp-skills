# 0014 — Skills in area folders; one shared reference folder

**Status:** agreed (5 Dec 2026). Amends 0010 (where limitations live, "skills/<name>" layout) and 0004 (where a reference file goes).

## Decision
- **Still one plugin, `plugins/pp-standards/`.** Nothing new beside it. Only this folder ships on install, so decisions, test reports and repo tools stay out of every install; a second plugin, if one ever earns it, goes beside it without moving anything.
- **Skills sit in area folders** inside the plugin, listed in `plugin.json` (`"skills": ["./canvas", "./flows", "./dataverse", "./phases"]`):
  - `canvas/`: `pp-canvas`, `pp-canvas-components`, `pp-canvas-visuals`, `pp-canvas-build`
  - `flows/`: `pp-flows` · `dataverse/`: `pp-dataverse`
  - `phases/`: `pp-adopt`, `pp-design`, later `pp-plan`, `pp-test`
- **Skill names stay `pp-…`.** Claude Code names a skill by its folder, never its path (`canvas/build/` would load as `build` and clash with a later flows build skill).
- **The reference rule: a file lives in the lowest folder that contains every skill that uses it.**
  | Used by | Lives in |
  |---|---|
  | one skill | that skill's `references/` |
  | several skills of one area | that area's `reference/` (for example `canvas/reference/`) |
  | skills from different areas | the plugin's top `reference/` |
  A file moves up only when a second skill actually links it, as part of the change that adds that second user. Files in a `reference/` folder never link to a skill.
- **Links to a shared file** use `${CLAUDE_PLUGIN_ROOT}/reference/<file>` and name the section to read.
- `evals/` and `hooks/` stay at the plugin root; eval cases stay keyed by skill name.

## Why
- The flat `skills/` list was mostly canvas and would only get longer as flows, Dataverse and the phase skills grow.
- The design phase needs the same limits and icon guidance as the build skill. Kept inside one skill, every other skill would either copy it or not see it.
- It follows the Interpretable Context Methodology's "every piece of information has one home; other files point there" and its one-way references (ICM: per-stage references plus a workspace `shared/` folder). The area level (`canvas/reference/`) is ours; ICM has none.

## Evidence
- `claude plugin validate plugins/pp-standards` finds every skill with `plugin.json` listing `./dataverse` and the rest still under `skills/` (the default folder is still scanned).
- Eval `pp-dataverse/shared-reference-reachable`: the moved skill reads `${CLAUDE_PLUGIN_ROOT}/reference/README.md` and answers from it, 1.00 with the plugin vs 0.00 without (3 runs each, Sonnet judge). `role-minimum-access` still 1.00 vs 0.00 after the move.
- Claude Code docs: the `skills` field takes a path or an array of paths, each holding `<name>/SKILL.md`; `${CLAUDE_PLUGIN_ROOT}` is substituted in skill content for resources shared between the plugin's skills.

## Not adopted
- ICM's 200-line cap on reference files (as in 0010): several references (charts, building a component) are long by nature; we keep a table of contents over 100 lines and send the agent to a named section.
- Numbered folders for skills: the folder name is the skill's name. Numbered phase folders remain a later idea for the client project (0010, *Later*).
