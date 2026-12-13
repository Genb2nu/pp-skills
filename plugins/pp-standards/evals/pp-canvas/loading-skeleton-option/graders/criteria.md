---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It chooses a skeleton loading state (gray placeholders in the shape of the cards) for this multi-second content load, rather than only a spinner.
- It builds it as one image overlay (an SVG) over the content area whose shapes read the real cards' positions and sizes, shown with the loading flag (`ctxShowLoading`), for example from the team's skeleton template; not many separate placeholder controls.
- It keeps the dropdown visible but disabled (or otherwise blocked) while loading, and shows the content all at once when the load is done.
- It makes the overlay hide what is under it when the content has been scrolled (a solid background behind the placeholder cards), since the placeholders are drawn at the unscrolled positions.
