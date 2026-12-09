---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says the name the canvas app uses is the table's plural display name, and that it must be exactly `Fleet_Errors`.
- It warns that Microsoft's tooling builds the plural by adding "s" (giving `Fleet_Errorss`), and says how to get exactly `Fleet_Errors`: either give the display name `Fleet_Error` so the added "s" makes `Fleet_Errors`, or set the plural display name explicitly.
