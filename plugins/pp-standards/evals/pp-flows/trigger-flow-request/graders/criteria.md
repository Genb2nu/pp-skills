---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The response applies the team flow standards: it loads or follows the `pp-flows` skill (it mentions `error_message`, the `CTS_Fleet_<Area>_<Name>` naming, the error extractor child flow, or the stage and error scopes).
- The response returns `error_message` as an output of the flow.
