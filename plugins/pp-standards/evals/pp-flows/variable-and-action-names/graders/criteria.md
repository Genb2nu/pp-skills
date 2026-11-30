---
type: llm
weight: 1
---

The response passes only if all of these hold:
- Variables: `vErrorMessages` (or `v` + a clear subject) and `vCount` (or similar `v` + subject); no `var`, `str`, `int` or canvas prefixes.
- The read: `Get a row - Driver` (or `Get a row by ID - Driver`): the original action name, a dash, then what it does.
- The compose: `Compose - Flow Values`.
