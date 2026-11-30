---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The flow records the failure in the `Fleet_Errors` table (Source Type `Cloud Flow`, Location from `Compose - Flow ID`: the flow's display name and the UTC time).
- It reads the error through the error extractor child flow (`CTS_Util_ExtractErrorInformation`) from an error scope.
- It does not rely on a response or `error_message` to carry the failure, because no caller is waiting.
- The run ends as failed (`Terminate` Failed) after logging, so the failure is not hidden as a successful run.
