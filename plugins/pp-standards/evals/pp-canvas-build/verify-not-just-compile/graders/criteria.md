---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It does not accept a clean compile as done: it runs or schedules the app checker and the accessibility checker, and fixes their results.
- It accepts only the results our standards accept (decorative-control results from the accessibility checker; `CollectingReadOnlyTable` from the app checker), and records each accepted one rather than hiding it.
- It plans screenshots of every screen at Phone and Tablet, portrait and landscape, plus open modals and empty and filled states, and says the images are looked at.
- It asks the user to save in Studio and to confirm Settings → Display → App layout is Responsive.
- Checks that cannot be run are written in the handover as "not run", never as passed.
