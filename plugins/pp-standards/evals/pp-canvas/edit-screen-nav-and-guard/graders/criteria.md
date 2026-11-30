---
type: llm
weight: 1
---

The response passes only if all of these hold:
- Navigation follows the breakpoint pattern: one navigation component placed twice, a side-rail instance inside a horizontal shell next to the main column with `Visible: =!fxIsMobileLayout`, and a bottom tab-bar instance after the shell with `Visible: =fxIsMobileLayout`. Not two different navigation controls, and not one control moved at run time.
- Unsaved work: Cancel and the navigation set `ctxLeaveTarget` before running `If(ctxIsDirty, Select(RD_btn_NavigateDirty), Select(RD_btn_Leave))`; `RD_btn_Leave` navigates to `ctxLeaveTarget`; `RD_btn_Initialize` sets its default. The navigation never navigates directly on the details screen.
- The screen's initialise logic (for example `RD_btn_Initialize`) resets every input (`Reset(...)` on the title and due-date inputs).
- The edit form is inputs inside a card container, validated with `fnValidate…` and saved with `fnSave…` (in `IfError`); no `Form` control.
- No library components: the modal, buttons and loading overlay are plain controls. Leave in the unsaved-changes modal uses a `Danger` alias (pointing at the design's red, since the design names no destructive colour); primary buttons use an `Action` alias, not `Primary…` names.
- The gallery row is opened by a transparent button that is the last child of the template, sized to the template, whose `Text` holds the row's accessible name; `OnSelect` is not on the gallery or on the labels.
- The loading spinner image has `TabIndex: =-1` and `AccessibleLabel` from `fxAppDefaults.Strings.Loading`.
