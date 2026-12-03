---
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

The project has `docs/project-conventions.md` (written by our adopt command). It says:

| Topic | This project | Example | Our standard |
|---|---|---|---|
| Control names | `<type prefix><Screen><Name>`, no separators | `btnOrdersSubmit` | differs: `<Abbr>_<type>_<Name>` |
| Colours | named formula `Palette` (`Brand`, `Surface`, `Ink`) | `Fill: =Palette.Brand` | differs: `fxTheme` |

Add a Cancel button to `DetailsScreen` that clears the quantity input `txtDetailsQty`. Give the control's name and its `Fill` formula.
