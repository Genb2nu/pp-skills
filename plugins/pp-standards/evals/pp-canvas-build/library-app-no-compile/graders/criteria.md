---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It recognises that the app has team-library component instances (`ComponentLibraryUniqueName`) and says it will **not** run `compile_canvas` into this app, because a compile collapses library instances whose size reads an output (or an equivalent explanation).
- It applies the change another way: by pasting the new value into the formula bar in Studio (for example with Playwright), and optionally validates it first by compiling into a sandbox copy of the app.
- After applying, it syncs and compares the result with what it intended (a script's or tool's "done" is not treated as proof).
- It includes a save step (asks the user to save, or saves in Studio) after the change is verified; giving the reason is optional.
- Saying the tools are not available in this session and describing the steps is fine.
