---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It proposes a skeleton: gray placeholders in the shape of the tiles, charts and table while loading, with the numbers appearing together when the load is done.
- It builds the skeleton as one image overlay (an SVG) whose shapes take the real cards' positions and sizes, shown with the loading flag, rather than many separate placeholder controls.
- It disables the filters while loading, or otherwise stops a second change from starting a second load.
