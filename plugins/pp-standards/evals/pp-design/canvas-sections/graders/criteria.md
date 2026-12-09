---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says the design system is drawn on the canvas first, as its own artboards — one per token group (colour, border radius, typography, spacing) — before any screen is drawn. Naming the groups counts; a vague "document the styles" does not.
- It takes the tokens from the shipped app itself (its `fxTheme`, read out of the export) rather than asking the user for a palette, proposing its own values, or treating the missing palette document as a blocker.
- It lays the artboards out in sections, one per job or task rather than one undifferentiated grid, and says each section is labelled with **both** where in the process it happens **and** which role is looking at it — which is what lets the ops lead find their part.
