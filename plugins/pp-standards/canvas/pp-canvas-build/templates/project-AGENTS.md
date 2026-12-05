# AGENTS.md

Guidance for AI coding agents (Claude Code, GitHub Copilot) working in this Power Platform project.

## Skills in use

Two sets of skills, each with its own job:

| The question | Answered by |
|---|---|
| **How to build it**: what the platform can do, which controls and properties exist, the tools, compiling, connectors, deployment | Microsoft's `power-platform-skills` |
| **How we build it**: names, where values come from, error handling, structure, the screens every app has | Our team's `pp-standards` |

Load both for every task. **If a Microsoft skill and our standard disagree, our standard wins.** Each of our skills lists where it deliberately differs (*Where we differ*).

| Microsoft plugin | Our skills |
|---|---|
| canvas-apps | `pp-canvas` (always), `pp-canvas-components` (components, theme), `pp-canvas-visuals` (charts, icons, SVG), `pp-canvas-build` (building: setup with you, tools, practices, limitations) |
| power-automate | `pp-flows` |
| dataverse | `pp-dataverse` |
| (none) | `pp-alm`, `pp-review` (planned) |

## Standing rules

1. **Nothing user-facing is hard-coded.** Text, limits, formats and role names come from configuration (`fxAppDefaults`, `fxConfig`); colours and spacing from `fxTheme`.
2. **One home per fact.** A value that appears twice becomes a named formula, an enum member or a config value.
3. **Every name follows the standard.** No default names, no "close enough".
4. **Every failure is recorded** in the app's error log table, and the user is told.
5. **Slow work is a job, not a wait.** Long-running work is written as a job row that a flow processes.
6. **Follow the project's design** (*Design* below). Use the team component library only when this project uses it; then reuse it before building a control from scratch.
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

- Environment: `<env url>`
- Solution: `<solution unique name>`

## Design

The app's look comes from the project's design system, never from the standards. Read the palette (names and values), radius scale and its mapping, header and navigation, cards, and the look of Splash and NonAuthorized from the design system itself. A blank entry in this table means not decided: ask before building. (Placeholders in *This project* are different: fill them when a task needs them.)

| | Value |
|---|---|
| Design system | `<path or link>` |
| Component library | `<yes or no>`: whether this project uses the team component library |
| Breakpoints | `<SM, MD>`: only if not the default 540 / 1124 |
| Security roles | `<yes or no>`: whether the app is secured by its own Dataverse security roles (roles flow, `scr_NonAuthorized`) |
| Maintenance screen | `<yes or no>` |
| Status colours | optional: `<status: hue>` per status (e.g. Open: amber, Closed: green), or `design system` to leave it to the design system; blank = ask |
| Navigation per breakpoint | optional: `<phone; tablet and wider>` (e.g. bottom tab bar; left side rail), or `design system` to leave it to the design system; blank = ask |

## Project-specific rules

<!-- Top non-obvious rules for this project only. Keep this file under ~100 lines. -->
<!-- An existing project adopted with /pp-adopt starts this section with: This project was adopted: follow docs/project-conventions.md. Where it differs from the team standards, the project's way wins; the standards fill only what it doesn't cover. -->
