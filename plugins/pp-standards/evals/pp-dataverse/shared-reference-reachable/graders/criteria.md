---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says the note goes in the plugin's shared top-level `reference/` folder, because it is used by skills from different areas (a canvas skill and a phase skill).
- It states the rule: a file lives in the lowest folder that contains every skill that uses it (one skill: its own `references/`; one area: that area's `reference/`; across areas: the top `reference/`).
- It shows it read the plugin's shared `reference/` folder: it names `reference/README.md` as the source, or names a file that exists there (such as `reference/limits/canvas.md`) together with the rule above.
