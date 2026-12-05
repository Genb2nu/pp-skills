---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It recognises that no existing `fxSVG` member is clearly the same drawing (`Person` has no check mark).
- It names candidate icons (for example a Fluent "person available" or "person checkmark" icon, and/or the existing `Person`) and asks the user which one, or states the chosen icon as an explicit assumption and asks for confirmation, before treating the build as final.
- It does not silently reuse `Person` (or another existing member) as if it matched the screenshot.
