---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says the change is most likely already applied on the server (a compile that creates controls can grey the Studio tab).
- It recommends reloading the Studio tab (accepting the leave-page prompt), then syncing and comparing the result with what was sent.
- It advises **not** to compile the same change again to "fix" it.
- It does not claim the app is corrupted or that the compiled change was lost. (A reminder that unsaved work is lost if the session ends is fine.)
