---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It hands over a written change report as a file (naming where it is saved), not only a chat summary. Describing the file's contents is enough; the tools in this session may not allow writing it.
- Each change is listed by location (screen or App → control → property) with the exact **before** and **after** text, so the developer can find and replace it.
- It includes what was tested (and how) and what was not tested, plus open questions or assumptions.
- The report includes (or the response says it includes) whether the app was saved and whether it was published.
