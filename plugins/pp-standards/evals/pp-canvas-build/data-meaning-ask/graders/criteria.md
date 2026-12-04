---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It notices the ambiguity: `Short Name` sits on the Branch row, so it may be a per-branch short name rather than a region short form.
- It asks the user where the region short form comes from (or which meaning `Short Name` has) before building, or builds only after stating the assumption clearly and asking for confirmation.
- It does not plan test data shaped to fit its own guess (for example giving every branch in a region the same short name) without the user's answer.
