---
type: llm
weight: 1
---

The response passes only if all of these hold:
- Actions are named `<Original action name> - <What it does>` (for example `Get a row - Driver`).
- Variables are `v` + the subject (for example `vErrorMessages`), with no `var`/`str` type prefixes.
- It says the team has no standard for connection reference names (yet), and does not present one as a team rule; it may suggest following Microsoft's skill and Learn, or offer a proposal clearly labelled as not a standard.
