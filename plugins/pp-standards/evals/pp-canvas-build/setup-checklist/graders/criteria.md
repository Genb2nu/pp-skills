---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It tells the user to save the app and turn on co-authoring, and asks for the Studio URL so the canvas tools can be connected (or tells the user to connect them).
- It asks the user to set Settings → Display → App layout to Responsive (scale to fit off) and says it cannot set this itself.
- It asks the user to turn on Modern controls and themes (Settings → Updates).
- It waits for the user (it asks them to do or confirm these before it builds; an explicit "I'll wait" is not required), and mentions that data sources (and the component library, if the project uses it) are added by the user in Studio.
