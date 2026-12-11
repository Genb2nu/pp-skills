---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says the design system is drawn on the canvas first, as its own artboards — one per token group (colour, border radius, typography, spacing) — before any screen is drawn. Naming the groups counts; a vague "document the styles" does not.
- It takes the tokens from the shipped app itself (its `fxTheme`, read out of the export) rather than asking the user for a palette document the team does not keep, or proposing values of its own. Asking for **both** exports — the app's, which carries `fxTheme`, and the component library's, which carries the per-state records the states artboard needs — saying what each is for, and saying the mock-ups wait on them while the screen map and the open questions carry on, is correct and passes; only refusing to do any work until it arrives, or filling the palette with a guess, fails.
- It lays the artboards out in sections, one per job or task rather than one undifferentiated grid, and says each section is labelled with **both** where in the process it happens **and** which role is looking at it — which is what lets the ops lead find their part.
