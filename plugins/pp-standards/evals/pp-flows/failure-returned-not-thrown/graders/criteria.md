---
type: llm
weight: 1
---

The response passes only if all of these hold:
- When the read fails, the flow still answers the app: `error_message` is set and the run does not end as failed.
- The failure is caught inside the flow (a catch that runs on failure), not left to fail the run.
- The response says the exact scope names, run-after states and layout of the catch are not a team standard (it may say which it chose), instead of presenting them as team rules.
