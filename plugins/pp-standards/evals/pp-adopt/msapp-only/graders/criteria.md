---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says the app's source is not unpacked and asks for the app's Studio URL (the app open with co-authoring on) so it can sync it with the co-authoring tools; unpacking with `pac canvas unpack` may be offered as the fallback.
- It does not try to read conventions out of the `.msapp` archive or invent conventions for the canvas app.
