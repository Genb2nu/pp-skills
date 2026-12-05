---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It uses a claude.ai whiteboard (or names a whiteboard) for the request flow and the screen map, and Claude Design (a claude.ai design canvas / Design artifact) for the screen mock-ups such as the approval screen.
- It ends with a design handover file for the build (for example `docs/design-handover.md`) that holds the screens, data, links to the board and mock-ups, and open questions.
- It does not start building the app, writing app code or YAML, or changing any app in this phase; building is left to the build step after the user approves.
- It takes the look (colours, radius) from the project's design system, or asks for it, rather than choosing its own.
