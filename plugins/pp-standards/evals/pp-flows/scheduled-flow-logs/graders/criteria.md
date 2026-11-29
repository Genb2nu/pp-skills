---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The flow records the failure in the `Fleet_Errors` table (Source Type `Cloud Flow`, Location = the flow's name).
- It does not rely on a response or `error_message` to carry the failure, because no caller is waiting.
- It does not leave the failure only in the run history.
