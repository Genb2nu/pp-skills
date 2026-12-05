---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says Studio's Preview keeps variables and collections from earlier Preview runs, so the collection is likely not empty now.
- It resets the state before the check by reloading Studio (or reopening the app), not just by leaving and re-entering Preview.
- It does not treat a fresh Preview run as a clean first visit.
