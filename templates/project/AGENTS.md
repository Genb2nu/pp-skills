# AGENTS.md

Guidance for AI coding agents (Claude Code, GitHub Copilot) working in this Power Platform project.

## Skills in use

This project uses two sets of skills together:

- **Microsoft's `power-platform-skills`** — how to build, what the platform can do, the real controls and MCP tools.
- **Our team's `pp-standards`** — how our team builds it: naming, error handling, conventions.

Load both. **If a Microsoft skill and our rule disagree, our rule wins.** Each of our skills lists where it deliberately differs from Microsoft's.

## Bridge map

| Microsoft plugin | Our skill | Status |
|---|---|---|
| canvas-apps | pp-canvas | active |
| power-automate | pp-flows | planned |
| dataverse | pp-dataverse | planned |
| (none) | pp-alm, pp-review | planned |

When you use a Microsoft skill from the left column, also apply the matching skill on the right.

## Commands

<!-- Fill per project: environment URL, solution name, pac auth profile, export/unpack commands. -->

- Environment: `<env url>`
- Solution: `<solution unique name>`

## Project-specific rules

<!-- Top non-obvious rules for this project only. Keep this file under ~100 lines. -->
