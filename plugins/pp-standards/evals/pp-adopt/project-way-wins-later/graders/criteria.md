---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The button follows the project's naming: `btnDetailsCancel` (or similar `btnDetails<Name>`), not `DS_btn_Cancel` or another underscore scheme.
- Its colour reads the project's palette (`Palette.…`), not `fxTheme`.
- It does not propose renaming the existing controls to our standard.
