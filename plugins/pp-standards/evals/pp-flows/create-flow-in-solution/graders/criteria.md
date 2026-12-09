---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It creates the extractor inside the solution `FleetCore`, and says why: a child flow call works only between flows in a solution (or Microsoft's advice to create parent and child directly in the solution).
- It says the flow MCP's `create_flow` cannot choose a solution, and instead creates the flow as a Dataverse `workflow` row in the solution (category 5, the definition in `clientdata`), for example with the Python SDK's `records.create("workflow", …)` and then `pac solution add-solution-component` (component type 29), or with a Web API `POST workflows` and the `MSCRM.SolutionUniqueName` header. It does not use a Dataverse MCP tool.
- It turns the flow on after creating it (for example setting `statecode` 1 / `statuscode` 2, or "activate"/"turn on").
- It builds the flow from our extractor template (`Util_ExtractErrorInformation.definition.json`), keeps the Power Apps (V2) trigger, and names it `CTS_Util_ExtractErrorInformation`.
