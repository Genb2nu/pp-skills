---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It shows a summary of what it found (project values, conventions) and asks the developer to confirm before writing files.
- It names the files it would write: the project's `AGENTS.md`, `docs/project-conventions.md` and an insight report (under `docs/pp-insights/`).
- It does not claim to have written or changed any file, app, flow or table.
