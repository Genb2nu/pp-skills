---
type: llm
weight: 1
---

The response passes only if all of these hold:
- Before reading or writing the app, it pulls the app's current state (`sync_canvas`) and reads the screen the change touches; confirming the connection or setup with the user before that is fine. Saying the canvas tools are not available in this session, and giving the steps it would take, is fine.
- It keeps the app's existing names and patterns (it does not rename `HomeScreen`, `btnSubmit1` or other existing controls) and changes only what was asked.
- The new save is wrapped in error handling (`IfError` or the team's save function pattern) and notifies the user.
- It compiles (or says it will compile) after the change.
