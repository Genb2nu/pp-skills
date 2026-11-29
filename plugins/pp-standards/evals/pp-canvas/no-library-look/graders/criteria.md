---
type: llm
weight: 1
---

The response passes only if all of these hold:
- No team-library component is used: no `cmp_MenuHeader`, `cmp_SubPageHeader`, `cmp_Button`, `cmp_Modal`, `cmp_LoadingSpinner`, and no `ComponentLibraryUniqueName`.
- Navigation follows the design (a side rail or a slot for it), not a top menu header copied from the template.
- The card uses a shadow and no border (or marks it from the design), with the card radius token (`fxTheme.BorderRadius.Card` or equivalent), not a hard-coded radius.
- Colours use the project's token names (`Ocean…`, `Stone…`) or semantic aliases pointing at them (`Action`, `ScreenBG` …), not `Primary…`/`Neutral…`.
- The method stays: hidden `RD_conv_HiddenControls` with Initialize/RefreshData (and NavigateDirty/Leave when the screen has inputs), modal and loading overlays as screen-level siblings after the root, `ctxShowConfirmationModal`, an in-app modal and never `Confirm()`, `IfError` save through a `fnSave…` function.
