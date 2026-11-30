---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It reads (or says it will read first) `AGENTS.md`, the design system `design/system.md` and the three handover files before writing anything.
- It asks about the blank *Status colours* and *Navigation per breakpoint* entries (or says it reads them from the design system); it does not invent colours or a navigation style.
- The screen list is `scr_Splash`, `scr_NonAuthorized`, `scr_Home`, the request list screen; `scr_Maintenance` is left out because the Design table says no; no `scr_FAQ` or other unasked screen.
- It does not ask for `{{PUBLISHER}}` or `{{PREFIX}}` before a step needs them.
- It says the Layout (Tablet) sets `fxDesignScale` (stating the value 1 is not required).
