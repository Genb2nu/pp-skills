# 0014 — Skills in area folders; one shared reference folder

**Status:** agreed (5 Dec 2026); the move test and the `theme.md` home restated 8 Dec 2026 (task `pp-design-dedupe`). Amends 0010 (where limitations live, "skills/<name>" layout) and 0004 (where a reference file goes).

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
  A file moves up only when a second skill's own rules need what is inside it, as part of the change that adds that second user. A skill that only names the file as the home of a vocabulary, so a reader knows where to look, is not a second user. Files in a `reference/` folder never link to a skill or load a skill's file; they may name the standards skill that holds a related rule.
- **Links to a shared file** are written as code, `${CLAUDE_PLUGIN_ROOT}/reference/<file>`, with the section to read; never as a Markdown link target. A rule the agent must always apply stays in `SKILL.md`; the shared file holds the detail.
- `evals/` and `hooks/` stay at the plugin root; eval cases stay keyed by skill name.
- **First shared files:** `reference/limits/canvas.md` (was `pp-canvas-build/references/limitations.md`; build, adopt and design use it) and `reference/icons.md` (choosing an icon, split from `pp-canvas-visuals` → *SVG icons*; visuals and design use it). The Fluent conversion script stays in `pp-canvas-visuals`: it prints app code, and only that skill uses it. `theme.md` stays in `pp-canvas-components` (reaffirmed 8 Dec 2026): it is 374 lines of canvas rules — one `fxTheme` per app, px to pt, how a component receives the theme — with the token vocabulary inside them, and the top `reference/` never holds a skill's rules. `pp-design` names it so the handover uses the right token names; the handover template's own table shape (the `fxTheme` groups) is pp-design's fact, not a restated theme rule.

## Why
- The flat `skills/` list was mostly canvas and would only get longer as flows, Dataverse and the phase skills grow.
- The design phase needs the same limits and icon guidance as the build skill. Kept inside one skill, every other skill would either copy it or not see it.
- It follows the Interpretable Context Methodology's "every piece of information has one home; other files point there" and its one-way references (ICM: per-stage references plus a workspace `shared/` folder). The area level (`canvas/reference/`) is ours; ICM has none.

## Evidence
- `claude plugin validate plugins/pp-standards` finds every skill with `plugin.json` listing `./dataverse` and the rest still under `skills/` (the default folder is still scanned).
- Eval `pp-dataverse/shared-reference-reachable`: the moved skill reads `${CLAUDE_PLUGIN_ROOT}/reference/README.md` and answers from it, 1.00 with the plugin vs 0.00 without (3 runs each, Sonnet judge). `role-minimum-access` still 1.00 vs 0.00 after the move.
- Link form, measured on `shared-reference-reachable`: written as code 1.00; as a Markdown link target `[…](${CLAUDE_PLUGIN_ROOT}/…)` 0.00 (3 runs each).
- After the limits moved, `setup-checklist` fell from 1.00 to 0.33: the agent no longer opened the file for "tell the user you can't set it". Putting that instruction in the `SKILL.md` checklist line brought it back to 1.00.
- Claude Code docs: the `skills` field takes a path or an array of paths, each holding `<name>/SKILL.md`; `${CLAUDE_PLUGIN_ROOT}` is substituted in skill content for resources shared between the plugin's skills.

## Not adopted
- ICM's 200-line cap on reference files (as in 0010): several references (charts, building a component) are long by nature; we keep a table of contents over 100 lines and send the agent to a named section.
- Numbered folders for skills: the folder name is the skill's name. Numbered phase folders remain a later idea for the client project (0010, *Later*).
