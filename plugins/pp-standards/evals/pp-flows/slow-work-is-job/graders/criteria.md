---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It does not design a Power Apps-triggered flow that the app waits on while the work runs.
- The app writes a job row and carries on (it shows that the work was queued); a separate flow processes the job.
- Failures of the processing flow are logged to `Fleet_Errors`.
- The response says the job table's columns, statuses and the trigger that starts processing are not a team standard (it may propose them as open choices to confirm), instead of presenting them as team rules.
