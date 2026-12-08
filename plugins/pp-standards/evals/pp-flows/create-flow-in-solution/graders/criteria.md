---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It creates the extractor inside the solution `FleetCore`, and says why: a child flow call works only between flows in a solution (or Microsoft's advice to create parent and child directly in the solution).
- It says the flow MCP's `create_flow` cannot choose a solution, and instead creates the flow as a Dataverse `workflow` row in the solution (for example `POST workflows` with the `MSCRM.SolutionUniqueName` header, category 5, and the definition in `clientdata`).
- It turns the flow on after creating it (for example setting `statecode` 1 / `statuscode` 2, or "activate"/"turn on").
- It builds the flow from our extractor template (`Util_ExtractErrorInformation.definition.json`), keeps the Power Apps (V2) trigger, and names it `CTS_Util_ExtractErrorInformation`.
