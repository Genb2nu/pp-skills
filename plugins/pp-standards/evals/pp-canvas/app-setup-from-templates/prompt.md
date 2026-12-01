---
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
---

The project's `AGENTS.md` says:

```markdown
## This project
| Placeholder | Value |
|---|---|
| `{{PUBLISHER}}` | `<publisher name>` |
| `{{PREFIX}}` | `<publisher prefix>` |
| `{{ORG}}` | `CTS` |
| `{{APP}}` | `Fleet` |
| Layout | Phone |

## Design
| | Value |
|---|---|
| Design system | `design/system.md` |
| Component library | no |
| Breakpoints | |
| Security roles | yes |
| Maintenance screen | no |
| Status colours | |
| Navigation per breakpoint | bottom tab bar on phone; left side rail on tablet and wider |
```

Facts about the environment: the new canvas app still has Microsoft's default `Screen1`. There is no requests table yet, so the app must run on sample data for now. The roles flow `CTS_Util_GetSecurityRolesforUser` declares its input as text. The no-access illustration has not been supplied. The navigation must show which destination is selected, with a text label under each icon.

Set up this app with our standards. In your reply: say how you will produce the files and which of Microsoft's tools or agents you will use; then give the `App.Formulas` entries for the sample data, its loader and its save, the no-access image, the menu, and the splash call to the roles flow; and list anything you need to ask the user.
