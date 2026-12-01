---
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
---

The project's `AGENTS.md` says:

```markdown
## Design
| | Value |
|---|---|
| Design system | `design/system.md` |
| Component library | no |
| Breakpoints | |
| Security roles | yes |
| Maintenance screen | no |
| Status colours | design system |
| Navigation per breakpoint | bottom tab bar on phone; left side rail on tablet and wider |
```

`design/system.md` says: palette "Ocean 10" #E5EEF6, "Ocean 100" #1D4F7A, "Stone 00" #FFFFFF, "Stone 10" #F2F2F2, "Stone 40" #CCCCCC, "Stone 90" #2E2E2E, "Red 10" #FCE9E9, "Red 100" #A31F1F. Radius scale S 4, M 8, L 12; buttons use M, cards use L. Links and primary actions are Ocean 100. No confirmation before save.

Build two screens for this canvas app as `.pa.yaml` in your reply:
1. `scr_Requests`: a list of requests in a gallery; tapping a row opens the request.
2. `scr_RequestDetails`: edits the selected request (title, due date) with Save and Cancel, guards unsaved changes, and shows a loading state while saving.
