---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

The canvas MCP is connected to an existing app. Its screens contain instances like this:

```yaml
- HS_cmp_MenuHeader:
    Control: CanvasComponent
    ComponentName: cmp_MenuHeader
    ComponentLibraryUniqueName: contoso_teamlibrary_1a2b3
    Properties:
      Height: =Self.ComponentHeight
```

Change the `App.Formulas` named formula `fxOpenRequests` so it also includes requests in "On Hold" status. Tell me exactly how you will apply and check the change, step by step.
