# AGENTS.md

Guidance for AI coding agents (Claude Code, GitHub Copilot) working in this Power Platform project.

## Skills in use

- **Microsoft's `power-platform-skills`** decide what the platform can do and how to author it: controls, properties, compiling, connectors, deployment.
- **Our team's `pp-standards`** decide how our team builds it: names, where values come from, error handling, structure.

Load both. **If a Microsoft skill and our standard disagree, our standard wins.** Each of our skills lists where it deliberately differs.

| Microsoft plugin | Our skills |
|---|---|
| canvas-apps | `pp-canvas` (always), `pp-canvas-components` (components, theme), `pp-canvas-visuals` (charts, icons, SVG) |
| power-automate | `pp-flows` (planned) |
| dataverse | `pp-dataverse` (planned) |
| (none) | `pp-alm`, `pp-review` (planned) |

## Standing rules

1. **Nothing user-facing is hard-coded.** Text, limits, formats and role names come from configuration (`fxAppDefaults`, `fxConfig`); colours and spacing from `fxTheme`.
2. **One home per fact.** A value that appears twice becomes a named formula, an enum member or a config value.
3. **Every name follows the standard.** No default names, no "close enough".
4. **Every failure is recorded** in the app's error log table, and the user is told.
5. **Slow work is a job, not a wait.** Long-running work is written as a job row that a flow processes.
6. **Follow the project's design.** Use the team component library only when this project uses it (below); then reuse it before building a control from scratch.
7. **Responsive by default.** One screen set for phone, tablet and desktop.
8. **Say what, not which version.** "A container", never a pinned control version.
9. **When no rule exists, say so.** Do not invent a standard; ask or flag it.

## This project

| Placeholder | Value |
|---|---|
| `{{PUBLISHER}}` | `<publisher name>` |
| `{{PREFIX}}` | `<publisher prefix>` |
| `{{ORG}}` | `<organisation code>` |
| `{{APP}}` | `<AppName>` |
| Layout | `<Phone or Tablet>`: the layout the canvas app was created with (`fxDesignScale` 2 or 1) |
| Component library | `<yes or no>`: whether this project's design uses the team component library |

- Environment: `<env url>`
- Solution: `<solution unique name>`

## Project-specific rules

<!-- Top non-obvious rules for this project only. Keep this file under ~100 lines. -->
