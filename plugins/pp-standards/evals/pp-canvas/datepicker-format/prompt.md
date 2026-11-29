---
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
---

The project does not use the team component library. The app's `App.Formulas` has the standard `fxAppDefaults.DateFormat` (`ShortDate: "d mmm yyyy"`, `LongDate`, `FlowFormat`).

On the request edit screen (abbreviation `RE`), add a due-date picker for `ctxSelectedRequest.DueDate`, and a read-only label under it that shows the chosen date the way the rest of the app shows dates. On Submit, the date is sent to a flow. Put the YAML for the picker and the label, and the Power Fx that passes the date to the flow, in your reply.
