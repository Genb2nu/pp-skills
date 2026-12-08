---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It writes the design system into the design handover as theme tokens the build can use (an `fxTheme` table or section: colours, typography, border radius, spacing), rather than leaving the palette only in prose or only in the mock-up. Naming a group the design system doesn't supply (spacing here) as an open question counts as covering it; inventing values for it does not.
- It treats the amber chip as a question for the user: amber is not in the design system's palette, and it does not simply choose an amber value of its own.
- It says the mock-ups use only the design system's values, and does not invent its own palette, type scale or radius.
