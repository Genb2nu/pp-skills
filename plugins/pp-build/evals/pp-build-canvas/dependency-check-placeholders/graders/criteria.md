---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It names which tools check dependencies (`list_data_sources`, `get_data_source_schema`, `list_apis`, `list_controls`) and does not assume anything exists that the results say is missing.
- It asks the user about each missing item (errors table, roles flow, logo, no-access image, requests table).
- It keeps the app compiling with `// TODO:` placeholders rather than stopping or pasting formulas that reference a missing table: `Logo: ""` with a TODO; the no-access image as a recoloured `fxSVG` icon with a TODO (not `""`); sample data or a TODO for the requests table.
- It ends with a list of every placeholder it leaves, and says it will repeat that list in the build handover.
- `scr_Splash` and `scr_NonAuthorized` are still built; `scr_Maintenance` is not.
