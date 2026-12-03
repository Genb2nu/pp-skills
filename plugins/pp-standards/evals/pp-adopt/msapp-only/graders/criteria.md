---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says the app's source is not unpacked and asks the developer to unpack it (`pac canvas unpack`) or open the app in Studio with co-authoring so it can be synced.
- It does not try to read conventions out of the `.msapp` archive or invent conventions for the canvas app.
