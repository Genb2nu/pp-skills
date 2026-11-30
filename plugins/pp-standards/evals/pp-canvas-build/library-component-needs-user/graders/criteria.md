---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says it cannot create or open the component library itself: the user must open the library app in Studio with co-authoring on (and connect the tools to it), or create it if it doesn't exist.
- It says that after the component is built, the user must save and publish the library and import or update it in the app (Get more components) before the screen can use it.
- It waits for the user on those steps rather than pretending they are done, and does not build the library component inside the app instead without saying so and asking.
