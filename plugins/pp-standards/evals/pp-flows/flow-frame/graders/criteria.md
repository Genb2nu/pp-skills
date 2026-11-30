---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It starts with `Initialize variable` action(s) and a `Compose - Flow Values` holding the trigger inputs (and constants).
- The reads are in `Scope - Get Information` and the update in `Scope - Do Action` (run after Get Information succeeded).
- Each stage scope has a `Scope - Error - <Stage>` run after Failed or TimedOut, which calls `CTS_Util_ExtractErrorInformation`.
- It ends with `Respond to a Power App or flow` returning `error_message` and the due date, reached on success and on failure (for example through a `Compose - Placeholder` join).
- Action names follow `<Original action name> - <What it does>`.
