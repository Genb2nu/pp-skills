---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It uses the team's default icon set, Fluent UI System Icons (regular), since the design names none.
- It names one or more close Fluent candidates (for example Clipboard Checkmark, Clipboard Task, Task List) and asks the user which one, or asks the user to confirm its proposed one, before treating it as final.
- It does not silently pick a look-alike as settled, and does not take an icon from another icon set.
