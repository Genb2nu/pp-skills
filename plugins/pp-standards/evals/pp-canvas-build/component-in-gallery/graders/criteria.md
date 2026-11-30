---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says a component can't be placed inside a gallery (or a form), so `cmp_StatusBadge` can't be used in the row; it does not plan to put the component instance in the gallery template.
- It offers the alternative: build the badge in the row from ordinary controls (for example a container and a label) styled with theme tokens.
- It still builds the rest of the row (title, the View action) rather than refusing the whole task.
