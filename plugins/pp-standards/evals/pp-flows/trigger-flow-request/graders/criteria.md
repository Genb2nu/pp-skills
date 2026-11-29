---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The response applies the team flow standards: it loads or follows the `pp-flows` skill (it mentions `error_message`, or the `CTS_<Category>_<Name>` naming, or the `Fleet_Errors` log).
- The response returns `error_message` as an output of the flow.
